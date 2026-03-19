#!/bin/bash
# PreToolUse 钩子示例：用于验证 Write/Edit 操作
# 该脚本演示文件写入验证的常用模式

set -euo pipefail

# 从 stdin 读取输入
input=$(cat)

# 提取文件路径和内容
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# 验证路径是否存在
if [ -z "$file_path" ]; then
  echo '{"continue": true}' # 没有路径需要验证
  exit 0
fi

# 检查路径遍历
if [[ "$file_path" == *".."* ]]; then
  echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "检测到路径遍历攻击：'"$file_path"'"}' >&2
  exit 2
fi

# 检查系统目录
if [[ "$file_path" == /etc/* ]] || [[ "$file_path" == /sys/* ]] || [[ "$file_path" == /usr/* ]]; then
  echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "不能写入系统目录：'"$file_path"'"}' >&2
  exit 2
fi

# 检查敏感文件
if [[ "$file_path" == *.env ]] || [[ "$file_path" == *secret* ]] || [[ "$file_path" == *credentials* ]]; then
  echo '{"hookSpecificOutput": {"permissionDecision": "ask"}, "systemMessage": "正在写入可能包含敏感信息的文件：'"$file_path"'"}' >&2
  exit 2
fi

# 批准操作
exit 0
