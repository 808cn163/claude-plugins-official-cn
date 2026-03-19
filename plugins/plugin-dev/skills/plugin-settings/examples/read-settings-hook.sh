#!/bin/bash
# 示例 hook：从 .claude/my-plugin.local.md 读取插件设置
# 演示设置驱动的 hook 行为的完整模式

set -euo pipefail

# 定义设置文件路径
SETTINGS_FILE=".claude/my-plugin.local.md"

# 设置文件不存在时快速退出
if [[ ! -f "$SETTINGS_FILE" ]]; then
  # 插件未配置——使用默认值或跳过
  exit 0
fi

# 解析 YAML frontmatter（--- 标记之间的所有内容）
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$SETTINGS_FILE")

# 提取配置字段
ENABLED=$(echo "$FRONTMATTER" | grep '^enabled:' | sed 's/enabled: *//' | sed 's/^"\(.*\)"$/\1/')
STRICT_MODE=$(echo "$FRONTMATTER" | grep '^strict_mode:' | sed 's/strict_mode: *//' | sed 's/^"\(.*\)"$/\1/')
MAX_SIZE=$(echo "$FRONTMATTER" | grep '^max_file_size:' | sed 's/max_file_size: *//')

# 已禁用时快速退出
if [[ "$ENABLED" != "true" ]]; then
  exit 0
fi

# 读取 hook 输入
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# 应用配置的验证规则
if [[ "$STRICT_MODE" == "true" ]]; then
  # 严格模式：执行所有检查
  if [[ "$file_path" == *".."* ]]; then
    echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "路径穿越已拦截（严格模式）"}' >&2
    exit 2
  fi

  if [[ "$file_path" == *".env"* ]] || [[ "$file_path" == *"secret"* ]]; then
    echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "敏感文件已拦截（严格模式）"}' >&2
    exit 2
  fi
else
  # 标准模式：仅基本检查
  if [[ "$file_path" == "/etc/"* ]] || [[ "$file_path" == "/sys/"* ]]; then
    echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "系统路径已拦截"}' >&2
    exit 2
  fi
fi

# 若已配置，检查文件大小
if [[ -n "$MAX_SIZE" ]] && [[ "$MAX_SIZE" =~ ^[0-9]+$ ]]; then
  content=$(echo "$input" | jq -r '.tool_input.content // empty')
  content_size=${#content}

  if [[ $content_size -gt $MAX_SIZE ]]; then
    echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "文件超过配置的最大大小：'"$MAX_SIZE"' 字节"}' >&2
    exit 2
  fi
fi

# 所有检查通过
exit 0
