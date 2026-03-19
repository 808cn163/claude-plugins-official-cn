#!/bin/bash
# Frontmatter 解析工具
# 从 .local.md 文件中提取 YAML frontmatter

set -euo pipefail

# 使用说明
show_usage() {
  echo "用法：$0 <settings-file.md> [field-name]"
  echo ""
  echo "示例："
  echo "  # 显示所有 frontmatter"
  echo "  $0 .claude/my-plugin.local.md"
  echo ""
  echo "  # 提取特定字段"
  echo "  $0 .claude/my-plugin.local.md enabled"
  echo ""
  echo "  # 在脚本中提取并使用"
  echo "  ENABLED=\$($0 .claude/my-plugin.local.md enabled)"
  exit 0
}

if [ $# -eq 0 ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
  show_usage
fi

FILE="$1"
FIELD="${2:-}"

# 验证文件
if [ ! -f "$FILE" ]; then
  echo "错误：文件未找到：$FILE" >&2
  exit 1
fi

# 提取 frontmatter
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$FILE")

if [ -z "$FRONTMATTER" ]; then
  echo "错误：$FILE 中未找到 frontmatter" >&2
  exit 1
fi

# 若未指定字段，输出所有 frontmatter
if [ -z "$FIELD" ]; then
  echo "$FRONTMATTER"
  exit 0
fi

# 提取特定字段
VALUE=$(echo "$FRONTMATTER" | grep "^${FIELD}:" | sed "s/${FIELD}: *//" | sed 's/^"\(.*\)"$/\1/' | sed "s/^'\(.*\)'$/\1/")

if [ -z "$VALUE" ]; then
  echo "错误：frontmatter 中未找到字段 '$FIELD'" >&2
  exit 1
fi

echo "$VALUE"
exit 0
