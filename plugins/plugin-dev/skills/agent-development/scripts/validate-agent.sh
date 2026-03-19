#!/bin/bash
# Agent 文件验证器
# 验证 agent Markdown 文件的结构和内容是否正确

set -euo pipefail

# 使用说明
if [ $# -eq 0 ]; then
  echo "Usage: $0 <path/to/agent.md>"
  echo ""
  echo "Validates agent file for:"
  echo "  - YAML frontmatter structure"
  echo "  - Required fields (name, description, model, color)"
  echo "  - Field formats and constraints"
  echo "  - System prompt presence and length"
  echo "  - Example blocks in description"
  exit 1
fi

AGENT_FILE="$1"

echo "🔍 正在验证代理文件：$AGENT_FILE"
echo ""

# 检查 1：文件是否存在
if [ ! -f "$AGENT_FILE" ]; then
  echo "❌ 文件未找到：$AGENT_FILE"
  exit 1
fi
echo "✅ 文件存在"

# 检查 2：是否以 --- 开头
FIRST_LINE=$(head -1 "$AGENT_FILE")
if [ "$FIRST_LINE" != "---" ]; then
  echo "❌ 文件必须以 YAML frontmatter（---）开头"
  exit 1
fi
echo "✅ 以 frontmatter 开头"

# 检查 3：是否有结束的 ---
if ! tail -n +2 "$AGENT_FILE" | grep -q '^---$'; then
  echo "❌ Frontmatter 未关闭（缺少第二个 ---）"
  exit 1
fi
echo "✅ Frontmatter 正确关闭"

# 提取 frontmatter 和系统提示词
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$AGENT_FILE")
SYSTEM_PROMPT=$(awk '/^---$/{i++; next} i>=2' "$AGENT_FILE")

# 检查 4：必填字段
echo ""
echo "检查必填字段..."

error_count=0
warning_count=0

# 检查 name 字段
NAME=$(echo "$FRONTMATTER" | grep '^name:' | sed 's/name: *//' | sed 's/^"\(.*\)"$/\1/')

if [ -z "$NAME" ]; then
  echo "❌ 缺少必填字段：name"
  ((error_count++))
else
  echo "✅ name: $NAME"

  # 验证 name 格式
  if ! [[  "$NAME" =~ ^[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]$ ]]; then
    echo "❌ name 必须以字母或数字开头/结尾，且只能包含字母、数字、连字符"
    ((error_count++))
  fi

  # 验证 name 长度
  name_length=${#NAME}
  if [ $name_length -lt 3 ]; then
    echo "❌ name 过短（最少 3 个字符）"
    ((error_count++))
  elif [ $name_length -gt 50 ]; then
    echo "❌ name 过长（最多 50 个字符）"
    ((error_count++))
  fi

  # 检查是否为通用名称
  if [[ "$NAME" =~ ^(helper|assistant|agent|tool)$ ]]; then
    echo "⚠️  name 过于通用：$NAME"
    ((warning_count++))
  fi
fi

# 检查 description 字段
DESCRIPTION=$(echo "$FRONTMATTER" | grep '^description:' | sed 's/description: *//')

if [ -z "$DESCRIPTION" ]; then
  echo "❌ 缺少必填字段：description"
  ((error_count++))
else
  desc_length=${#DESCRIPTION}
  echo "✅ description：${desc_length} 个字符"

  if [ $desc_length -lt 10 ]; then
    echo "⚠️  description 过短（建议最少 10 个字符）"
    ((warning_count++))
  elif [ $desc_length -gt 5000 ]; then
    echo "⚠️  description 过长（超过 5000 个字符）"
    ((warning_count++))
  fi

  # 检查是否包含 example 块
  if ! echo "$DESCRIPTION" | grep -q '<example>'; then
    echo "⚠️  description 应包含 <example> 块以便触发"
    ((warning_count++))
  fi

  # 检查是否包含 "Use this agent when" 模式
  if ! echo "$DESCRIPTION" | grep -qi 'use this agent when'; then
    echo "⚠️  description 应以 'Use this agent when...' 开头"
    ((warning_count++))
  fi
fi

# 检查 model 字段
MODEL=$(echo "$FRONTMATTER" | grep '^model:' | sed 's/model: *//')

if [ -z "$MODEL" ]; then
  echo "❌ 缺少必填字段：model"
  ((error_count++))
else
  echo "✅ model: $MODEL"

  case "$MODEL" in
    inherit|sonnet|opus|haiku)
      # 合法的模型值
      ;;
    *)
      echo "⚠️  未知的 model：$MODEL（合法值：inherit、sonnet、opus、haiku）"
      ((warning_count++))
      ;;
  esac
fi

# 检查 color 字段
COLOR=$(echo "$FRONTMATTER" | grep '^color:' | sed 's/color: *//')

if [ -z "$COLOR" ]; then
  echo "❌ 缺少必填字段：color"
  ((error_count++))
else
  echo "✅ color: $COLOR"

  case "$COLOR" in
    blue|cyan|green|yellow|magenta|red)
      # 合法的颜色值
      ;;
    *)
      echo "⚠️  未知的 color：$COLOR（合法值：blue、cyan、green、yellow、magenta、red）"
      ((warning_count++))
      ;;
  esac
fi

# 检查 tools 字段（可选）
TOOLS=$(echo "$FRONTMATTER" | grep '^tools:' | sed 's/tools: *//')

if [ -n "$TOOLS" ]; then
  echo "✅ tools: $TOOLS"
else
  echo "💡 tools：未指定（代理可访问所有工具）"
fi

# 检查 5：系统提示词
echo ""
echo "检查系统提示词..."

if [ -z "$SYSTEM_PROMPT" ]; then
  echo "❌ 系统提示词为空"
  ((error_count++))
else
  prompt_length=${#SYSTEM_PROMPT}
  echo "✅ 系统提示词：$prompt_length 个字符"

  if [ $prompt_length -lt 20 ]; then
    echo "❌ 系统提示词过短（最少 20 个字符）"
    ((error_count++))
  elif [ $prompt_length -gt 10000 ]; then
    echo "⚠️  系统提示词过长（超过 10000 个字符）"
    ((warning_count++))
  fi

  # 检查是否使用第二人称
  if ! echo "$SYSTEM_PROMPT" | grep -q "You are\|You will\|Your"; then
    echo "⚠️  系统提示词应使用第二人称（You are...、You will...）"
    ((warning_count++))
  fi

  # 检查是否有结构性内容
  if ! echo "$SYSTEM_PROMPT" | grep -qi "responsibilities\|process\|steps"; then
    echo "💡 建议添加清晰的职责或流程步骤"
  fi

  if ! echo "$SYSTEM_PROMPT" | grep -qi "output"; then
    echo "💡 建议定义输出格式期望"
  fi
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ $error_count -eq 0 ] && [ $warning_count -eq 0 ]; then
  echo "✅ 所有检查通过！"
  exit 0
elif [ $error_count -eq 0 ]; then
  echo "⚠️  验证通过，但有 $warning_count 个警告"
  exit 0
else
  echo "❌ 验证失败：$error_count 个错误，$warning_count 个警告"
  exit 1
fi
