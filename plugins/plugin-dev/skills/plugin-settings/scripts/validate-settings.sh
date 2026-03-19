#!/bin/bash
# 设置文件验证器
# 验证 .claude/plugin-name.local.md 的结构

set -euo pipefail

# 使用说明
if [ $# -eq 0 ]; then
  echo "用法：$0 <path/to/settings.local.md>"
  echo ""
  echo "验证插件设置文件的以下内容："
  echo "  - 文件存在性与可读性"
  echo "  - YAML frontmatter 结构"
  echo "  - 必需的 --- 标记"
  echo "  - 字段格式"
  echo ""
  echo "示例：$0 .claude/my-plugin.local.md"
  exit 1
fi

SETTINGS_FILE="$1"

echo "🔍 正在验证设置文件：$SETTINGS_FILE"
echo ""

# 检查 1：文件存在
if [ ! -f "$SETTINGS_FILE" ]; then
  echo "❌ 文件未找到：$SETTINGS_FILE"
  exit 1
fi
echo "✅ 文件存在"

# 检查 2：文件可读
if [ ! -r "$SETTINGS_FILE" ]; then
  echo "❌ 文件不可读"
  exit 1
fi
echo "✅ 文件可读"

# 检查 3：包含 frontmatter 标记
MARKER_COUNT=$(grep -c '^---$' "$SETTINGS_FILE" 2>/dev/null || echo "0")

if [ "$MARKER_COUNT" -lt 2 ]; then
  echo "❌ frontmatter 无效：找到 $MARKER_COUNT 个 '---' 标记（至少需要 2 个）"
  echo "   预期格式："
  echo "   ---"
  echo "   field: value"
  echo "   ---"
  echo "   内容..."
  exit 1
fi
echo "✅ frontmatter 标记存在"

# 检查 4：提取并验证 frontmatter
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$SETTINGS_FILE")

if [ -z "$FRONTMATTER" ]; then
  echo "❌ frontmatter 为空（--- 标记之间无内容）"
  exit 1
fi
echo "✅ frontmatter 不为空"

# 检查 5：frontmatter 具有有效的 YAML 结构
if ! echo "$FRONTMATTER" | grep -q ':'; then
  echo "⚠️  警告：frontmatter 中无 key:value 对"
fi

# 检查 6：查找常见字段
echo ""
echo "检测到的字段："
echo "$FRONTMATTER" | grep '^[a-z_][a-z0-9_]*:' | while IFS=':' read -r key value; do
  echo "  - $key: ${value:0:50}"
done

# 检查 7：验证常见布尔字段
for field in enabled strict_mode; do
  VALUE=$(echo "$FRONTMATTER" | grep "^${field}:" | sed "s/${field}: *//" || true)
  if [ -n "$VALUE" ]; then
    if [ "$VALUE" != "true" ] && [ "$VALUE" != "false" ]; then
      echo "⚠️  字段 '$field' 应为布尔值（true/false），当前值为：$VALUE"
    fi
  fi
done

# 检查 8：检查正文是否存在
BODY=$(awk '/^---$/{i++; next} i>=2' "$SETTINGS_FILE")

echo ""
if [ -n "$BODY" ]; then
  BODY_LINES=$(echo "$BODY" | wc -l | tr -d ' ')
  echo "✅ markdown 正文存在（$BODY_LINES 行）"
else
  echo "⚠️  无 markdown 正文（仅含 frontmatter）"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ 设置文件结构有效"
echo ""
echo "提醒：对此文件的修改需要重启 Claude Code 才能生效"
exit 0
