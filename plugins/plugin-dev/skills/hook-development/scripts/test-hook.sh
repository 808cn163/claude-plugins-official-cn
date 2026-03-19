#!/bin/bash
# 钩子测试辅助工具
# 使用样本输入测试钩子并显示输出结果

set -euo pipefail

# 显示用法说明
show_usage() {
  echo "用法：$0 [选项] <hook-script> <test-input.json>"
  echo ""
  echo "选项："
  echo "  -h, --help      显示此帮助信息"
  echo "  -v, --verbose   显示详细执行信息"
  echo "  -t, --timeout N 设置超时时间（秒，默认：60）"
  echo ""
  echo "示例："
  echo "  $0 validate-bash.sh test-input.json"
  echo "  $0 -v -t 30 validate-write.sh write-input.json"
  echo ""
  echo "创建样本测试输入："
  echo "  $0 --create-sample <event-type>"
  exit 0
}

# 创建样本输入
create_sample() {
  event_type="$1"

  case "$event_type" in
    PreToolUse)
      cat <<'EOF'
{
  "session_id": "test-session",
  "transcript_path": "/tmp/transcript.txt",
  "cwd": "/tmp/test-project",
  "permission_mode": "ask",
  "hook_event_name": "PreToolUse",
  "tool_name": "Write",
  "tool_input": {
    "file_path": "/tmp/test.txt",
    "content": "Test content"
  }
}
EOF
      ;;
    PostToolUse)
      cat <<'EOF'
{
  "session_id": "test-session",
  "transcript_path": "/tmp/transcript.txt",
  "cwd": "/tmp/test-project",
  "permission_mode": "ask",
  "hook_event_name": "PostToolUse",
  "tool_name": "Bash",
  "tool_result": "Command executed successfully"
}
EOF
      ;;
    Stop|SubagentStop)
      cat <<'EOF'
{
  "session_id": "test-session",
  "transcript_path": "/tmp/transcript.txt",
  "cwd": "/tmp/test-project",
  "permission_mode": "ask",
  "hook_event_name": "Stop",
  "reason": "Task appears complete"
}
EOF
      ;;
    UserPromptSubmit)
      cat <<'EOF'
{
  "session_id": "test-session",
  "transcript_path": "/tmp/transcript.txt",
  "cwd": "/tmp/test-project",
  "permission_mode": "ask",
  "hook_event_name": "UserPromptSubmit",
  "user_prompt": "Test user prompt"
}
EOF
      ;;
    SessionStart|SessionEnd)
      cat <<'EOF'
{
  "session_id": "test-session",
  "transcript_path": "/tmp/transcript.txt",
  "cwd": "/tmp/test-project",
  "permission_mode": "ask",
  "hook_event_name": "SessionStart"
}
EOF
      ;;
    *)
      echo "未知事件类型：$event_type"
      echo "有效类型：PreToolUse, PostToolUse, Stop, SubagentStop, UserPromptSubmit, SessionStart, SessionEnd"
      exit 1
      ;;
  esac
}

# 解析参数
VERBOSE=false
TIMEOUT=60

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help)
      show_usage
      ;;
    -v|--verbose)
      VERBOSE=true
      shift
      ;;
    -t|--timeout)
      TIMEOUT="$2"
      shift 2
      ;;
    --create-sample)
      create_sample "$2"
      exit 0
      ;;
    *)
      break
      ;;
  esac
done

if [ $# -ne 2 ]; then
  echo "错误：缺少必填参数"
  echo ""
  show_usage
fi

HOOK_SCRIPT="$1"
TEST_INPUT="$2"

# 验证输入
if [ ! -f "$HOOK_SCRIPT" ]; then
  echo "❌ 错误：找不到钩子脚本：$HOOK_SCRIPT"
  exit 1
fi

if [ ! -x "$HOOK_SCRIPT" ]; then
  echo "⚠️  警告：钩子脚本不可执行，尝试使用 bash 运行..."
  HOOK_SCRIPT="bash $HOOK_SCRIPT"
fi

if [ ! -f "$TEST_INPUT" ]; then
  echo "❌ 错误：找不到测试输入：$TEST_INPUT"
  exit 1
fi

# 验证测试输入 JSON
if ! jq empty "$TEST_INPUT" 2>/dev/null; then
  echo "❌ 错误：测试输入不是有效的 JSON"
  exit 1
fi

echo "🧪 正在测试钩子：$HOOK_SCRIPT"
echo "📥 输入：$TEST_INPUT"
echo ""

if [ "$VERBOSE" = true ]; then
  echo "输入 JSON："
  jq . "$TEST_INPUT"
  echo ""
fi

# 初始化环境变量
export CLAUDE_PROJECT_DIR="${CLAUDE_PROJECT_DIR:-/tmp/test-project}"
export CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(pwd)}"
export CLAUDE_ENV_FILE="${CLAUDE_ENV_FILE:-/tmp/test-env-$$}"

if [ "$VERBOSE" = true ]; then
  echo "环境变量："
  echo "  CLAUDE_PROJECT_DIR=$CLAUDE_PROJECT_DIR"
  echo "  CLAUDE_PLUGIN_ROOT=$CLAUDE_PLUGIN_ROOT"
  echo "  CLAUDE_ENV_FILE=$CLAUDE_ENV_FILE"
  echo ""
fi

# 运行钩子
echo "▶️  正在运行钩子（超时：${TIMEOUT}s）..."
echo ""

start_time=$(date +%s)

set +e
output=$(timeout "$TIMEOUT" bash -c "cat '$TEST_INPUT' | $HOOK_SCRIPT" 2>&1)
exit_code=$?
set -e

end_time=$(date +%s)
duration=$((end_time - start_time))

# 分析结果
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "结果："
echo ""
echo "退出码：$exit_code"
echo "耗时：${duration}s"
echo ""

case $exit_code in
  0)
    echo "✅ 钩子已批准/成功"
    ;;
  2)
    echo "🚫 钩子已阻止/拒绝"
    ;;
  124)
    echo "⏱️  钩子在 ${TIMEOUT}s 后超时"
    ;;
  *)
    echo "⚠️  钩子返回了意外的退出码：$exit_code"
    ;;
esac

echo ""
echo "输出："
if [ -n "$output" ]; then
  echo "$output"
  echo ""

  # 尝试解析为 JSON
  if echo "$output" | jq empty 2>/dev/null; then
    echo "已解析的 JSON 输出："
    echo "$output" | jq .
  fi
else
  echo "（无输出）"
fi

# 检查环境文件
if [ -f "$CLAUDE_ENV_FILE" ]; then
  echo ""
  echo "已创建环境文件："
  cat "$CLAUDE_ENV_FILE"
  rm -f "$CLAUDE_ENV_FILE"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ $exit_code -eq 0 ] || [ $exit_code -eq 2 ]; then
  echo "✅ 测试成功完成"
  exit 0
else
  echo "❌ 测试失败"
  exit 1
fi
