# 高级钩子使用场景

本参考文档介绍高级钩子模式与技术，适用于复杂的自动化工作流。

## 多阶段验证

结合命令钩子与提示词钩子实现分层验证：

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/quick-check.sh",
          "timeout": 5
        },
        {
          "type": "prompt",
          "prompt": "对 bash 命令进行深度分析：$TOOL_INPUT",
          "timeout": 15
        }
      ]
    }
  ]
}
```

**使用场景：** 先进行快速确定性检查，再进行智能分析

**quick-check.sh 示例：**
```bash
#!/bin/bash
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command')

# 对安全命令立即放行
if [[ "$command" =~ ^(ls|pwd|echo|date|whoami)$ ]]; then
  exit 0
fi

# 将复杂情况交由提示词钩子处理
exit 0
```

命令钩子快速放行明显安全的命令，提示词钩子分析其余所有命令。

## 条件钩子执行

根据环境或上下文执行钩子：

```bash
#!/bin/bash
# 仅在 CI 环境中运行
if [ -z "$CI" ]; then
  echo '{"continue": true}' # 非 CI 环境跳过
  exit 0
fi

# 在 CI 中执行验证逻辑
input=$(cat)
# ... 验证代码 ...
```

**使用场景：**
- CI 与本地开发环境的差异化行为
- 项目特定验证
- 用户特定规则

**示例：对受信用户跳过某些检查：**
```bash
#!/bin/bash
# 对管理员用户跳过详细检查
if [ "$USER" = "admin" ]; then
  exit 0
fi

# 对其他用户执行完整验证
input=$(cat)
# ... 验证代码 ...
```

## 通过状态实现钩子链

使用临时文件在钩子之间共享状态：

```bash
# 钩子 1：分析并保存状态
#!/bin/bash
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command')

# 分析命令
risk_level=$(calculate_risk "$command")
echo "$risk_level" > /tmp/hook-state-$$

exit 0
```

```bash
# 钩子 2：使用保存的状态
#!/bin/bash
risk_level=$(cat /tmp/hook-state-$$ 2>/dev/null || echo "unknown")

if [ "$risk_level" = "high" ]; then
  echo "检测到高风险操作" >&2
  exit 2
fi
```

**重要说明：** 此方式仅适用于顺序钩子事件（如 PreToolUse 后接 PostToolUse），不适用于并行钩子。

## 动态钩子配置

根据项目配置修改钩子行为：

```bash
#!/bin/bash
cd "$CLAUDE_PROJECT_DIR" || exit 1

# 读取项目特定配置
if [ -f ".claude-hooks-config.json" ]; then
  strict_mode=$(jq -r '.strict_mode' .claude-hooks-config.json)

  if [ "$strict_mode" = "true" ]; then
    # 应用严格验证
    # ...
  else
    # 应用宽松验证
    # ...
  fi
fi
```

**.claude-hooks-config.json 示例：**
```json
{
  "strict_mode": true,
  "allowed_commands": ["ls", "pwd", "grep"],
  "forbidden_paths": ["/etc", "/sys"]
}
```

## 上下文感知的提示词钩子

利用会话记录和上下文进行智能决策：

```json
{
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "查阅 $TRANSCRIPT_PATH 处的完整会话记录。检查：1) 代码修改后是否执行了测试？2) 构建是否成功？3) 用户所有问题是否均已回答？4) 是否有未完成的工作？仅当一切完成时返回 'approve'。"
        }
      ]
    }
  ]
}
```

LLM 可读取会话记录文件并作出上下文感知的决策。

## 性能优化

### 缓存验证结果

```bash
#!/bin/bash
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
cache_key=$(echo -n "$file_path" | md5sum | cut -d' ' -f1)
cache_file="/tmp/hook-cache-$cache_key"

# 检查缓存
if [ -f "$cache_file" ]; then
  cache_age=$(($(date +%s) - $(stat -f%m "$cache_file" 2>/dev/null || stat -c%Y "$cache_file")))
  if [ "$cache_age" -lt 300 ]; then  # 5 分钟缓存
    cat "$cache_file"
    exit 0
  fi
fi

# 执行验证
result='{"decision": "approve"}'

# 缓存结果
echo "$result" > "$cache_file"
echo "$result"
```

### 并行执行优化

由于钩子并行运行，设计时应保证各钩子相互独立：

```json
{
  "PreToolUse": [
    {
      "matcher": "Write",
      "hooks": [
        {
          "type": "command",
          "command": "bash check-size.sh",
          "timeout": 2
        },
        {
          "type": "command",
          "command": "bash check-path.sh",
          "timeout": 2
        },
        {
          "type": "prompt",
          "prompt": "检查内容安全性",
          "timeout": 10
        }
      ]
    }
  ]
}
```

三个钩子同时执行，从而降低总延迟。

## 跨事件工作流

跨不同事件协调钩子：

**SessionStart - 初始化追踪：**
```bash
#!/bin/bash
# 初始化会话追踪
echo "0" > /tmp/test-count-$$
echo "0" > /tmp/build-count-$$
```

**PostToolUse - 追踪事件：**
```bash
#!/bin/bash
input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name')

if [ "$tool_name" = "Bash" ]; then
  command=$(echo "$input" | jq -r '.tool_result')
  if [[ "$command" == *"test"* ]]; then
    count=$(cat /tmp/test-count-$$ 2>/dev/null || echo "0")
    echo $((count + 1)) > /tmp/test-count-$$
  fi
fi
```

**Stop - 基于追踪结果进行验证：**
```bash
#!/bin/bash
test_count=$(cat /tmp/test-count-$$ 2>/dev/null || echo "0")

if [ "$test_count" -eq 0 ]; then
  echo '{"decision": "block", "reason": "未执行任何测试"}' >&2
  exit 2
fi
```

## 与外部系统集成

### Slack 通知

```bash
#!/bin/bash
input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name')
decision="blocked"

# 向 Slack 发送通知
curl -X POST "$SLACK_WEBHOOK" \
  -H 'Content-Type: application/json' \
  -d "{\"text\": \"钩子已拦截 ${tool_name} 操作\"}" \
  2>/dev/null

echo '{"decision": "deny"}' >&2
exit 2
```

### 数据库日志记录

```bash
#!/bin/bash
input=$(cat)

# 写入数据库日志
psql "$DATABASE_URL" -c "INSERT INTO hook_logs (event, data) VALUES ('PreToolUse', '$input')" \
  2>/dev/null

exit 0
```

### 指标采集

```bash
#!/bin/bash
input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name')

# 向监控系统发送指标
echo "hook.pretooluse.${tool_name}:1|c" | nc -u -w1 statsd.local 8125

exit 0
```

## 安全模式

### 限流

```bash
#!/bin/bash
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command')

# 追踪命令频率
rate_file="/tmp/hook-rate-$$"
current_minute=$(date +%Y%m%d%H%M)

if [ -f "$rate_file" ]; then
  last_minute=$(head -1 "$rate_file")
  count=$(tail -1 "$rate_file")

  if [ "$current_minute" = "$last_minute" ]; then
    if [ "$count" -gt 10 ]; then
      echo '{"decision": "deny", "reason": "超出频率限制"}' >&2
      exit 2
    fi
    count=$((count + 1))
  else
    count=1
  fi
else
  count=1
fi

echo "$current_minute" > "$rate_file"
echo "$count" >> "$rate_file"

exit 0
```

### 审计日志

```bash
#!/bin/bash
input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name')
timestamp=$(date -Iseconds)

# 追加到审计日志
echo "$timestamp | $USER | $tool_name | $input" >> ~/.claude/audit.log

exit 0
```

### 密钥检测

```bash
#!/bin/bash
input=$(cat)
content=$(echo "$input" | jq -r '.tool_input.content')

# 检查常见密钥模式
if echo "$content" | grep -qE "(api[_-]?key|password|secret|token).{0,20}['"]?[A-Za-z0-9]{20}"; then
  echo '{"decision": "deny", "reason": "内容中检测到潜在密钥"}' >&2
  exit 2
fi

exit 0
```

## 高级钩子测试

### 钩子脚本单元测试

```bash
# test-hook.sh
#!/bin/bash

# 测试 1：放行安全命令
result=$(echo '{"tool_input": {"command": "ls"}}' | bash validate-bash.sh)
if [ $? -eq 0 ]; then
  echo "✓ 测试 1 通过"
else
  echo "✗ 测试 1 失败"
fi

# 测试 2：拦截危险命令
result=$(echo '{"tool_input": {"command": "rm -rf /"}}' | bash validate-bash.sh)
if [ $? -eq 2 ]; then
  echo "✓ 测试 2 通过"
else
  echo "✗ 测试 2 失败"
fi
```

### 集成测试

创建能够覆盖完整钩子工作流的测试场景：

```bash
# integration-test.sh
#!/bin/bash

# 初始化测试环境
export CLAUDE_PROJECT_DIR="/tmp/test-project"
export CLAUDE_PLUGIN_ROOT="$(pwd)"
mkdir -p "$CLAUDE_PROJECT_DIR"

# 测试 SessionStart 钩子
echo '{}' | bash hooks/session-start.sh
if [ -f "/tmp/session-initialized" ]; then
  echo "✓ SessionStart 钩子正常"
else
  echo "✗ SessionStart 钩子失败"
fi

# 清理
rm -rf "$CLAUDE_PROJECT_DIR"
```

## 高级钩子最佳实践

1. **保持钩子独立**：不依赖执行顺序
2. **设置超时时间**：为每种钩子类型设置合理的超时限制
3. **优雅处理错误**：提供清晰的错误信息
4. **记录复杂逻辑**：在 README 中说明高级模式
5. **充分测试**：覆盖边缘情况和失败场景
6. **监控性能**：追踪钩子执行时间
7. **版本化配置**：使用版本控制管理钩子配置
8. **提供逃生通道**：允许用户在必要时绕过钩子

## 常见陷阱

### ❌ 假设钩子有固定执行顺序

```bash
# 错误：假设钩子按特定顺序运行
# 钩子 1 保存状态，钩子 2 读取状态
# 这可能失败，因为钩子是并行运行的！
```

### ❌ 长时间运行的钩子

```bash
# 错误：钩子运行 2 分钟
sleep 120
# 这将超时并阻塞工作流
```

### ❌ 未捕获的异常

```bash
# 错误：脚本在意外输入时崩溃
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
cat "$file_path"  # 文件不存在时失败
```

### ✅ 正确的错误处理

```bash
# 正确：优雅处理错误
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
if [ ! -f "$file_path" ]; then
  echo '{"continue": true, "systemMessage": "文件未找到，跳过检查"}' >&2
  exit 0
fi
```

## 总结

高级钩子模式能够在保证可靠性和性能的前提下实现复杂的自动化。当基础钩子无法满足需求时，可使用这些技术——但始终优先考虑简洁性和可维护性。
