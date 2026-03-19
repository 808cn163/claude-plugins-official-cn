#!/bin/bash

# Ralph Loop 设置脚本
# 为会话内 Ralph 循环创建状态文件

set -euo pipefail

# 解析参数
PROMPT_PARTS=()
MAX_ITERATIONS=0
COMPLETION_PROMISE="null"

# 解析选项和位置参数
while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help)
      cat << 'HELP_EOF'
Ralph 循环 - 交互式自引用开发循环

用法：
  /ralph-loop [提示词...] [选项]

参数：
  提示词...    启动循环的初始提示词（可多词，无需引号）

选项：
  --max-iterations <n>           自动停止前的最大迭代次数（默认：无限）
  --completion-promise '<文本>'  承诺短语（多词时务必加引号）
  -h, --help                     显示此帮助信息

说明：
  在当前会话中启动 Ralph 循环。停止钩子会阻止退出，
  并将输出反馈为输入，直到完成或达到迭代次数上限。

  要标志完成，必须输出：<promise>你的短语</promise>

适用场景：
  - 需要查看进度的交互式迭代
  - 需要自我纠错和改进的任务
  - 了解 Ralph 的工作原理

示例：
  /ralph-loop 构建一个 Todo API --completion-promise '完成' --max-iterations 20
  /ralph-loop --max-iterations 10 修复认证 Bug
  /ralph-loop 重构缓存层  （永久运行）
  /ralph-loop --completion-promise '任务完成' 创建 REST API

停止方式：
  仅通过达到 --max-iterations 或检测到 --completion-promise 来停止
  无法手动停止——Ralph 默认无限运行！

监控方式：
  # 查看当前迭代次数：
  grep '^iteration:' .claude/ralph-loop.local.md

  # 查看完整状态：
  head -10 .claude/ralph-loop.local.md
HELP_EOF
      exit 0
      ;;
    --max-iterations)
      if [[ -z "${2:-}" ]]; then
        echo "❌ 错误：--max-iterations 需要一个数字参数" >&2
        echo "" >&2
        echo "   有效示例：" >&2
        echo "     --max-iterations 10" >&2
        echo "     --max-iterations 50" >&2
        echo "     --max-iterations 0  （无限）" >&2
        echo "" >&2
        echo "   你输入了：--max-iterations（未跟数字）" >&2
        exit 1
      fi
      if ! [[ "$2" =~ ^[0-9]+$ ]]; then
        echo "❌ 错误：--max-iterations 必须为非负整数，当前值：$2" >&2
        echo "" >&2
        echo "   有效示例：" >&2
        echo "     --max-iterations 10" >&2
        echo "     --max-iterations 50" >&2
        echo "     --max-iterations 0  （无限）" >&2
        echo "" >&2
        echo "   无效值：小数（10.5）、负数（-5）、文本" >&2
        exit 1
      fi
      MAX_ITERATIONS="$2"
      shift 2
      ;;
    --completion-promise)
      if [[ -z "${2:-}" ]]; then
        echo "❌ 错误：--completion-promise 需要一个文本参数" >&2
        echo "" >&2
        echo "   有效示例：" >&2
        echo "     --completion-promise '完成'" >&2
        echo "     --completion-promise '任务完成'" >&2
        echo "     --completion-promise '所有测试通过'" >&2
        echo "" >&2
        echo "   你输入了：--completion-promise（未跟文本）" >&2
        echo "" >&2
        echo "   注意：多词承诺必须加引号！" >&2
        exit 1
      fi
      COMPLETION_PROMISE="$2"
      shift 2
      ;;
    *)
      # Non-option argument - collect all as prompt parts
      PROMPT_PARTS+=("$1")
      shift
      ;;
  esac
done

# 用空格连接所有提示词片段
PROMPT="${PROMPT_PARTS[*]:-}"

# 验证提示词不为空
if [[ -z "$PROMPT" ]]; then
  echo "❌ 错误：未提供提示词" >&2
  echo "" >&2
  echo "   Ralph 需要一个任务描述才能工作。" >&2
  echo "" >&2
  echo "   示例：" >&2
  echo "     /ralph-loop 构建一个 Todo REST API" >&2
  echo "     /ralph-loop 修复认证 Bug --max-iterations 20" >&2
  echo "     /ralph-loop --completion-promise '完成' 重构代码" >&2
  echo "" >&2
  echo "   查看所有选项：/ralph-loop --help" >&2
  exit 1
fi

# 为停止钩子创建状态文件（带 YAML 前置元数据的 markdown）
mkdir -p .claude

# 如果完成承诺包含特殊字符或不为 null，则为 YAML 加引号
if [[ -n "$COMPLETION_PROMISE" ]] && [[ "$COMPLETION_PROMISE" != "null" ]]; then
  COMPLETION_PROMISE_YAML="\"$COMPLETION_PROMISE\""
else
  COMPLETION_PROMISE_YAML="null"
fi

cat > .claude/ralph-loop.local.md <<EOF
---
active: true
iteration: 1
session_id: ${CLAUDE_CODE_SESSION_ID:-}
max_iterations: $MAX_ITERATIONS
completion_promise: $COMPLETION_PROMISE_YAML
started_at: "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
---

$PROMPT
EOF

# 输出设置信息
cat <<EOF
🔄 当前会话中 Ralph 循环已激活！

迭代次数：1
最大迭代次数：$(if [[ $MAX_ITERATIONS -gt 0 ]]; then echo $MAX_ITERATIONS; else echo "无限"; fi)
完成承诺：$(if [[ "$COMPLETION_PROMISE" != "null" ]]; then echo "${COMPLETION_PROMISE//\"/}（仅在为真时输出——不得撒谎！）"; else echo "无（将永久运行）"; fi)

停止钩子现已激活。当你尝试退出时，相同的提示词将
再次发送给你。你可在文件中看到之前的工作成果，形成一个
自引用循环，让你在同一任务上持续迭代改进。

监控方式：head -10 .claude/ralph-loop.local.md

⚠️  警告：此循环无法手动停止！除非设置了 --max-iterations
    或 --completion-promise，否则将无限运行。

🔄
EOF

# 如果提供了初始提示词，则输出
if [[ -n "$PROMPT" ]]; then
  echo ""
  echo "$PROMPT"
fi

# 如果设置了完成承诺，则显示相关要求
if [[ "$COMPLETION_PROMISE" != "null" ]]; then
  echo ""
  echo "═══════════════════════════════════════════════════════════"
  echo "重要——Ralph 循环完成承诺"
  echo "═══════════════════════════════════════════════════════════"
  echo ""
  echo "要完成此循环，请输出以下确切文本："
  echo "  <promise>$COMPLETION_PROMISE</promise>"
  echo ""
  echo "严格要求（请勿违反）："
  echo "  ✓ 严格按照上方所示使用 <promise> XML 标签"
  echo "  ✓ 声明必须完全且毫无疑义地为真"
  echo "  ✓ 不得输出虚假声明以退出循环"
  echo "  ✓ 即使你认为应该退出，也不得撒谎"
  echo ""
  echo "重要——不得绕过循环："
  echo "  即使你认为自己陷入僵局、任务不可能完成，"
  echo "  或运行时间过长——你也绝不能输出虚假的承诺声明。"
  echo "  循环的设计是持续运行，直到承诺真正成立为止。"
  echo "  请相信这个过程。"
  echo ""
  echo "  如果循环应该停止，承诺声明自然会成真。"
  echo "  不要通过撒谎来强行结束。"
  echo "═══════════════════════════════════════════════════════════"
fi
