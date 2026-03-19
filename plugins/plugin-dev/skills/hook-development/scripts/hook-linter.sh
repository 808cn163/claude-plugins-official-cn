#!/bin/bash
# 钩子代码检查工具
# 检查钩子脚本中的常见问题和最佳实践违规

set -euo pipefail

# 用法说明
if [ $# -eq 0 ]; then
  echo "用法：$0 <hook-script.sh> [hook-script2.sh ...]"
  echo ""
  echo "检查钩子脚本中的以下问题："
  echo "  - Shebang 是否存在"
  echo "  - set -euo pipefail 的使用"
  echo "  - 从 stdin 读取输入"
  echo "  - 正确的错误处理"
  echo "  - 变量引号"
  echo "  - 退出码的使用"
  echo "  - 硬编码路径"
  echo "  - 超时注意事项"
  exit 1
fi

check_script() {
  local script="$1"
  local warnings=0
  local errors=0

  echo "🔍 正在检查：$script"
  echo ""

  if [ ! -f "$script" ]; then
    echo "❌ 错误：找不到文件"
    return 1
  fi

  # 检查 1：是否可执行
  if [ ! -x "$script" ]; then
    echo "⚠️  不可执行（请运行 chmod +x $script）"
    ((warnings++))
  fi

  # 检查 2：Shebang
  first_line=$(head -1 "$script")
  if [[ ! "$first_line" =~ ^#!/ ]]; then
    echo "❌ 缺少 shebang（#!/bin/bash）"
    ((errors++))
  fi

  # 检查 3：set -euo pipefail
  if ! grep -q "set -euo pipefail" "$script"; then
    echo "⚠️  缺少 'set -euo pipefail'（建议添加以确保安全）"
    ((warnings++))
  fi

  # 检查 4：是否从 stdin 读取输入
  if ! grep -q "cat\|read" "$script"; then
    echo "⚠️  似乎没有从 stdin 读取输入"
    ((warnings++))
  fi

  # 检查 5：是否使用 jq 解析 JSON
  if grep -q "tool_input\|tool_name" "$script" && ! grep -q "jq" "$script"; then
    echo "⚠️  解析了钩子输入但未使用 jq"
    ((warnings++))
  fi

  # 检查 6：变量是否加引号
  if grep -E '\$[A-Za-z_][A-Za-z0-9_]*[^"]' "$script" | grep -v '#' | grep -q .; then
    echo "⚠️  检测到可能未加引号的变量（注入风险）"
    echo "   请始终使用双引号：\"\$variable\" 而非 \$variable"
    ((warnings++))
  fi

  # 检查 7：硬编码路径
  if grep -E '^[^#]*/home/|^[^#]*/usr/|^[^#]*/opt/' "$script" | grep -q .; then
    echo "⚠️  检测到硬编码的绝对路径"
    echo "   请使用 \$CLAUDE_PROJECT_DIR 或 \$CLAUDE_PLUGIN_ROOT"
    ((warnings++))
  fi

  # 检查 8：是否使用 CLAUDE_PLUGIN_ROOT
  if ! grep -q "CLAUDE_PLUGIN_ROOT\|CLAUDE_PROJECT_DIR" "$script"; then
    echo "💡 提示：使用 \$CLAUDE_PLUGIN_ROOT 引用插件相对路径"
  fi

  # 检查 9：退出码
  if ! grep -q "exit 0\|exit 2" "$script"; then
    echo "⚠️  没有明确的退出码（应使用 exit 0 或 exit 2）"
    ((warnings++))
  fi

  # 检查 10：PreToolUse/Stop 钩子的 JSON 输出
  if grep -q "PreToolUse\|Stop" "$script"; then
    if ! grep -q "permissionDecision\|decision" "$script"; then
      echo "💡 提示：PreToolUse/Stop 钩子应输出决策 JSON"
    fi
  fi

  # 检查 11：长时间运行的命令
  if grep -E 'sleep [0-9]{3,}|while true' "$script" | grep -v '#' | grep -q .; then
    echo "⚠️  检测到可能长时间运行的代码"
    echo "   钩子应快速完成（< 60 秒）"
    ((warnings++))
  fi

  # 检查 12：错误信息是否写入 stderr
  if grep -q 'echo.*".*error\|Error\|denied\|Denied' "$script"; then
    if ! grep -q '>&2' "$script"; then
      echo "⚠️  错误信息应写入 stderr（>&2）"
      ((warnings++))
    fi
  fi

  # 检查 13：输入验证
  if ! grep -q "if.*empty\|if.*null\|if.*-z" "$script"; then
    echo "💡 提示：建议验证输入字段不为空"
  fi

  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  if [ $errors -eq 0 ] && [ $warnings -eq 0 ]; then
    echo "✅ 未发现问题"
    return 0
  elif [ $errors -eq 0 ]; then
    echo "⚠️  发现 $warnings 个警告"
    return 0
  else
    echo "❌ 发现 $errors 个错误和 $warnings 个警告"
    return 1
  fi
}

echo "🔎 钩子脚本检查工具"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

total_errors=0

for script in "$@"; do
  if ! check_script "$script"; then
    ((total_errors++))
  fi
  echo ""
done

if [ $total_errors -eq 0 ]; then
  echo "✅ 所有脚本均通过检查"
  exit 0
else
  echo "❌ $total_errors 个脚本存在错误"
  exit 1
fi
