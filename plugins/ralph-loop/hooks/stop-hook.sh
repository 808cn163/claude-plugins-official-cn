#!/bin/bash

# Ralph Loop 停止钩子
# 当 ralph-loop 处于活跃状态时阻止会话退出
# 将 Claude 的输出作为输入反馈，以继续循环

set -euo pipefail

# 从标准输入读取钩子输入（高级停止钩子 API）
HOOK_INPUT=$(cat)

# 检查 ralph-loop 是否处于活跃状态
RALPH_STATE_FILE=".claude/ralph-loop.local.md"

if [[ ! -f "$RALPH_STATE_FILE" ]]; then
  # 无活跃循环 - 允许退出
  exit 0
fi

# 解析 markdown 前置元数据（--- 之间的 YAML）并提取值
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$RALPH_STATE_FILE")
ITERATION=$(echo "$FRONTMATTER" | grep '^iteration:' | sed 's/iteration: *//')
MAX_ITERATIONS=$(echo "$FRONTMATTER" | grep '^max_iterations:' | sed 's/max_iterations: *//')
# 提取 completion_promise 并去除首尾引号（如有）
COMPLETION_PROMISE=$(echo "$FRONTMATTER" | grep '^completion_promise:' | sed 's/completion_promise: *//' | sed 's/^"\(.*\)"$/\1/')

# 会话隔离：状态文件是项目级的，但 Stop 钩子会在该项目的每个 Claude Code 会话中触发。
# 如果循环由另一个会话启动，当前会话不应阻塞（或修改状态文件）。
# 不含 session_id 的旧版状态文件会直接通过（保留旧行为）。
STATE_SESSION=$(echo "$FRONTMATTER" | grep '^session_id:' | sed 's/session_id: *//' || true)
HOOK_SESSION=$(echo "$HOOK_INPUT" | jq -r '.session_id // ""')
if [[ -n "$STATE_SESSION" ]] && [[ "$STATE_SESSION" != "$HOOK_SESSION" ]]; then
  exit 0
fi

# 在执行算术运算前验证数值字段
if [[ ! "$ITERATION" =~ ^[0-9]+$ ]]; then
  echo "⚠️  Ralph 循环：状态文件已损坏" >&2
  echo "   文件：$RALPH_STATE_FILE" >&2
  echo "   问题：'iteration' 字段不是有效数字（当前值：'$ITERATION'）" >&2
  echo "" >&2
  echo "   通常原因：状态文件被手动编辑或写入时损坏。" >&2
  echo "   Ralph 循环正在停止。请重新运行 /ralph-loop 从头开始。" >&2
  rm "$RALPH_STATE_FILE"
  exit 0
fi

if [[ ! "$MAX_ITERATIONS" =~ ^[0-9]+$ ]]; then
  echo "⚠️  Ralph 循环：状态文件已损坏" >&2
  echo "   文件：$RALPH_STATE_FILE" >&2
  echo "   问题：'max_iterations' 字段不是有效数字（当前值：'$MAX_ITERATIONS'）" >&2
  echo "" >&2
  echo "   通常原因：状态文件被手动编辑或写入时损坏。" >&2
  echo "   Ralph 循环正在停止。请重新运行 /ralph-loop 从头开始。" >&2
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 检查是否达到最大迭代次数
if [[ $MAX_ITERATIONS -gt 0 ]] && [[ $ITERATION -ge $MAX_ITERATIONS ]]; then
  echo "🛑 Ralph 循环：已达到最大迭代次数（$MAX_ITERATIONS）。"
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 从钩子输入中获取转录文件路径
TRANSCRIPT_PATH=$(echo "$HOOK_INPUT" | jq -r '.transcript_path')

if [[ ! -f "$TRANSCRIPT_PATH" ]]; then
  echo "⚠️  Ralph 循环：未找到会话记录文件" >&2
  echo "   期望路径：$TRANSCRIPT_PATH" >&2
  echo "   这种情况不寻常，可能表示 Claude Code 内部问题。" >&2
  echo "   Ralph 循环正在停止。" >&2
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 从转录文件中读取最后一条助手消息（JSONL 格式 - 每行一个 JSON）
# 首先检查是否存在助手消息
if ! grep -q '"role":"assistant"' "$TRANSCRIPT_PATH"; then
  echo "⚠️  Ralph 循环：会话记录中未找到助手消息" >&2
  echo "   会话记录：$TRANSCRIPT_PATH" >&2
  echo "   这种情况不寻常，可能表示会话记录格式存在问题" >&2
  echo "   Ralph 循环正在停止。" >&2
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 提取最近的助手文本块。
#
# Claude Code 将每个内容块（text/tool_use/thinking）作为独立的
# JSONL 行写入，全部带有 role=assistant。因此读取最后 N 条助手行，
# 仅保留文本块，并取最后一条。
#
# 限制为最后 100 条助手行，以控制长会话中 jq 的 slurp 输入大小。
LAST_LINES=$(grep '"role":"assistant"' "$TRANSCRIPT_PATH" | tail -n 100)
if [[ -z "$LAST_LINES" ]]; then
  echo "⚠️  Ralph 循环：提取助手消息失败" >&2
  echo "   Ralph 循环正在停止。" >&2
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 解析最近的行并提取最后一个文本块。
# 当不存在文本块时（如全为工具调用的轮次），`last // ""` 返回空字符串。
# 这没问题：空文本意味着没有 <promise> 标签，循环继续执行。
# （暂时禁用 errexit，以便通过 $? 检查捕获 jq 失败）
set +e
LAST_OUTPUT=$(echo "$LAST_LINES" | jq -rs '
  map(.message.content[]? | select(.type == "text") | .text) | last // ""
' 2>&1)
JQ_EXIT=$?
set -e

# 检查 jq 是否执行成功
if [[ $JQ_EXIT -ne 0 ]]; then
  echo "⚠️  Ralph 循环：解析助手消息 JSON 失败" >&2
  echo "   错误：$LAST_OUTPUT" >&2
  echo "   可能表示会话记录格式存在问题。" >&2
  echo "   Ralph 循环正在停止。" >&2
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 检查完成承诺（仅在已设置时）
if [[ "$COMPLETION_PROMISE" != "null" ]] && [[ -n "$COMPLETION_PROMISE" ]]; then
  # 使用 Perl 提取 <promise> 标签中的文本，支持多行
  # -0777 读入全部输入，s 标志使 . 匹配换行符
  # .*? 为非贪婪模式（匹配第一个标签），空白字符已规范化
  PROMISE_TEXT=$(echo "$LAST_OUTPUT" | perl -0777 -pe 's/.*?<promise>(.*?)<\/promise>.*/$1/s; s/^\s+|\s+$//g; s/\s+/ /g' 2>/dev/null || echo "")

  # 使用 = 进行字面字符串比较（非模式匹配）
  # [[ ]] 中的 == 会进行 glob 模式匹配，遇到 *、?、[ 等字符时会出错
  if [[ -n "$PROMISE_TEXT" ]] && [[ "$PROMISE_TEXT" = "$COMPLETION_PROMISE" ]]; then
    echo "✅ Ralph 循环：检测到 <promise>$COMPLETION_PROMISE</promise>"
    rm "$RALPH_STATE_FILE"
    exit 0
  fi
fi

# 尚未完成 - 使用相同提示词继续循环
NEXT_ITERATION=$((ITERATION + 1))

# 提取提示词（关闭 --- 之后的全部内容）
# 跳过第一个 --- 行，跳过直到第二个 --- 行，然后打印之后的全部内容
# 使用 i>=2 而非 i==2，以处理提示词内容中含有 --- 的情况
PROMPT_TEXT=$(awk '/^---$/{i++; next} i>=2' "$RALPH_STATE_FILE")

if [[ -z "$PROMPT_TEXT" ]]; then
  echo "⚠️  Ralph 循环：状态文件已损坏或不完整" >&2
  echo "   文件：$RALPH_STATE_FILE" >&2
  echo "   问题：未找到提示词文本" >&2
  echo "" >&2
  echo "   通常原因：" >&2
  echo "     • 状态文件被手动编辑" >&2
  echo "     • 文件在写入时损坏" >&2
  echo "" >&2
  echo "   Ralph 循环正在停止。请重新运行 /ralph-loop 从头开始。" >&2
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 更新前置元数据中的迭代次数（兼容 macOS 和 Linux）
# 创建临时文件，然后原子性替换
TEMP_FILE="${RALPH_STATE_FILE}.tmp.$$"
sed "s/^iteration: .*/iteration: $NEXT_ITERATION/" "$RALPH_STATE_FILE" > "$TEMP_FILE"
mv "$TEMP_FILE" "$RALPH_STATE_FILE"

# 构建包含迭代次数和完成承诺信息的系统消息
if [[ "$COMPLETION_PROMISE" != "null" ]] && [[ -n "$COMPLETION_PROMISE" ]]; then
  SYSTEM_MSG="🔄 Ralph 第 $NEXT_ITERATION 次迭代 | 停止方式：输出 <promise>$COMPLETION_PROMISE</promise>（仅当声明为真时——不得撒谎退出！）"
else
  SYSTEM_MSG="🔄 Ralph 第 $NEXT_ITERATION 次迭代 | 未设置完成承诺——循环将无限运行"
fi

# 输出 JSON 以阻止停止并将提示词反馈回去
# "reason" 字段包含将被发回给 Claude 的提示词
jq -n \
  --arg prompt "$PROMPT_TEXT" \
  --arg msg "$SYSTEM_MSG" \
  '{
    "decision": "block",
    "reason": $prompt,
    "systemMessage": $msg
  }'

# 钩子执行成功，退出码为 0
exit 0
