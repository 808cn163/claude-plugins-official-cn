#!/bin/bash
# 钩子 Schema 验证工具
# 验证 hooks.json 的结构并检查常见问题

set -euo pipefail

# 用法说明
if [ $# -eq 0 ]; then
  echo "用法：$0 <path/to/hooks.json>"
  echo ""
  echo "验证钩子配置文件中的以下内容："
  echo "  - 有效的 JSON 语法"
  echo "  - 必填字段"
  echo "  - 钩子类型的有效性"
  echo "  - 匹配器模式"
  echo "  - 超时时间范围"
  exit 1
fi

HOOKS_FILE="$1"

if [ ! -f "$HOOKS_FILE" ]; then
  echo "❌ 错误：找不到文件：$HOOKS_FILE"
  exit 1
fi

echo "🔍 正在验证钩子配置：$HOOKS_FILE"
echo ""

# 检查 1：JSON 语法合法性
echo "正在检查 JSON 语法..."
if ! jq empty "$HOOKS_FILE" 2>/dev/null; then
  echo "❌ JSON 语法无效"
  exit 1
fi
echo "✅ JSON 有效"

# 检查 2：根结构
echo ""
echo "正在检查根结构..."
VALID_EVENTS=("PreToolUse" "PostToolUse" "UserPromptSubmit" "Stop" "SubagentStop" "SessionStart" "SessionEnd" "PreCompact" "Notification")

for event in $(jq -r 'keys[]' "$HOOKS_FILE"); do
  found=false
  for valid_event in "${VALID_EVENTS[@]}"; do
    if [ "$event" = "$valid_event" ]; then
      found=true
      break
    fi
  done

  if [ "$found" = false ]; then
    echo "⚠️  未知事件类型：$event"
  fi
done
echo "✅ 根结构有效"

# 检查 3：验证每个钩子
echo ""
echo "正在验证各个钩子..."

error_count=0
warning_count=0

for event in $(jq -r 'keys[]' "$HOOKS_FILE"); do
  hook_count=$(jq -r ".\"$event\" | length" "$HOOKS_FILE")

  for ((i=0; i<hook_count; i++)); do
    # 检查 matcher 字段是否存在
    matcher=$(jq -r ".\"$event\"[$i].matcher // empty" "$HOOKS_FILE")
    if [ -z "$matcher" ]; then
      echo "❌ $event[$i]: 缺少 'matcher' 字段"
      ((error_count++))
      continue
    fi

    # 检查 hooks 数组是否存在
    hooks=$(jq -r ".\"$event\"[$i].hooks // empty" "$HOOKS_FILE")
    if [ -z "$hooks" ] || [ "$hooks" = "null" ]; then
      echo "❌ $event[$i]: 缺少 'hooks' 数组"
      ((error_count++))
      continue
    fi

    # 验证数组中的每个钩子
    hook_array_count=$(jq -r ".\"$event\"[$i].hooks | length" "$HOOKS_FILE")

    for ((j=0; j<hook_array_count; j++)); do
      hook_type=$(jq -r ".\"$event\"[$i].hooks[$j].type // empty" "$HOOKS_FILE")

      if [ -z "$hook_type" ]; then
        echo "❌ $event[$i].hooks[$j]: 缺少 'type' 字段"
        ((error_count++))
        continue
      fi

      if [ "$hook_type" != "command" ] && [ "$hook_type" != "prompt" ]; then
        echo "❌ $event[$i].hooks[$j]: 类型 '$hook_type' 无效（必须为 'command' 或 'prompt'）"
        ((error_count++))
        continue
      fi

      # 检查类型相关字段
      if [ "$hook_type" = "command" ]; then
        command=$(jq -r ".\"$event\"[$i].hooks[$j].command // empty" "$HOOKS_FILE")
        if [ -z "$command" ]; then
          echo "❌ $event[$i].hooks[$j]: command 类型钩子必须包含 'command' 字段"
          ((error_count++))
        else
          # 检查是否存在硬编码路径
          if [[ "$command" == /* ]] && [[ "$command" != *'${CLAUDE_PLUGIN_ROOT}'* ]]; then
            echo "⚠️  $event[$i].hooks[$j]: 检测到硬编码的绝对路径，建议使用 \${CLAUDE_PLUGIN_ROOT}"
            ((warning_count++))
          fi
        fi
      elif [ "$hook_type" = "prompt" ]; then
        prompt=$(jq -r ".\"$event\"[$i].hooks[$j].prompt // empty" "$HOOKS_FILE")
        if [ -z "$prompt" ]; then
          echo "❌ $event[$i].hooks[$j]: prompt 类型钩子必须包含 'prompt' 字段"
          ((error_count++))
        fi

        # 检查提示词钩子是否用于支持的事件
        if [ "$event" != "Stop" ] && [ "$event" != "SubagentStop" ] && [ "$event" != "UserPromptSubmit" ] && [ "$event" != "PreToolUse" ]; then
          echo "⚠️  $event[$i].hooks[$j]: prompt 类型钩子在 $event 上可能不完全支持（最佳用于 Stop、SubagentStop、UserPromptSubmit、PreToolUse）"
          ((warning_count++))
        fi
      fi

      # 检查超时时间
      timeout=$(jq -r ".\"$event\"[$i].hooks[$j].timeout // empty" "$HOOKS_FILE")
      if [ -n "$timeout" ] && [ "$timeout" != "null" ]; then
        if ! [[ "$timeout" =~ ^[0-9]+$ ]]; then
          echo "❌ $event[$i].hooks[$j]: 超时时间必须是数字"
          ((error_count++))
        elif [ "$timeout" -gt 600 ]; then
          echo "⚠️  $event[$i].hooks[$j]: 超时时间 $timeout 秒过长（最大 600 秒）"
          ((warning_count++))
        elif [ "$timeout" -lt 5 ]; then
          echo "⚠️  $event[$i].hooks[$j]: 超时时间 $timeout 秒过短"
          ((warning_count++))
        fi
      fi
    done
  done
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $error_count -eq 0 ] && [ $warning_count -eq 0 ]; then
  echo "✅ 所有检查均通过！"
  exit 0
elif [ $error_count -eq 0 ]; then
  echo "⚠️  验证通过，但有 $warning_count 个警告"
  exit 0
else
  echo "❌ 验证失败，发现 $error_count 个错误和 $warning_count 个警告"
  exit 1
fi
