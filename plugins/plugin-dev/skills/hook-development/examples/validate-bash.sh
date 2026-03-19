#!/bin/bash
# PreToolUse 钩子示例：用于验证 Bash 命令
# 该脚本演示 bash 命令验证的常用模式

set -euo pipefail

# 从 stdin 读取输入
input=$(cat)

# 提取命令
command=$(echo "$input" | jq -r '.tool_input.command // empty')

# 验证命令是否存在
if [ -z "$command" ]; then
  echo '{"continue": true}' # 没有命令需要验证
  exit 0
fi

# 检查明显安全的命令（快速放行）
if [[ "$command" =~ ^(ls|pwd|echo|date|whoami)(\s|$) ]]; then
  exit 0
fi

# 检查破坏性操作
if [[ "$command" == *"rm -rf"* ]] || [[ "$command" == *"rm -fr"* ]]; then
  echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "检测到危险命令：rm -rf"}' >&2
  exit 2
fi

# 检查其他危险命令
if [[ "$command" == *"dd if="* ]] || [[ "$command" == *"mkfs"* ]] || [[ "$command" == *"> /dev/"* ]]; then
  echo '{"hookSpecificOutput": {"permissionDecision": "deny"}, "systemMessage": "检测到危险的系统操作"}' >&2
  exit 2
fi

# 检查权限提升
if [[ "$command" == sudo* ]] || [[ "$command" == su* ]]; then
  echo '{"hookSpecificOutput": {"permissionDecision": "ask"}, "systemMessage": "命令需要提升权限"}' >&2
  exit 2
fi

# 批准操作
exit 0
