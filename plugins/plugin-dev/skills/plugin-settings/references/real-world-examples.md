# 插件设置真实案例

深入分析生产插件如何使用 `.claude/plugin-name.local.md` 模式。

## multi-agent-swarm 插件

### 设置文件结构

**.claude/multi-agent-swarm.local.md：**

```markdown
---
agent_name: auth-implementation
task_number: 3.5
pr_number: 1234
coordinator_session: team-leader
enabled: true
dependencies: ["Task 3.4"]
additional_instructions: "使用 JWT token，不使用 session"
---

# 任务：实现认证

为 REST API 构建基于 JWT 的认证。

## 需求
- JWT token 生成与验证
- Refresh token 流程
- 安全密码哈希

## 成功标准
- 认证端点已实现
- 测试通过（100% 覆盖率）
- PR 已创建且 CI 绿色
- 文档已更新

## 协调
依赖 Task 3.4（用户模型）。
向 'team-leader' 会话报告状态。
```

### 使用方式

**文件：** `hooks/agent-stop-notification.sh`

**用途：** 当代理进入空闲状态时向协调者发送通知

**实现：**

```bash
#!/bin/bash
set -euo pipefail

SWARM_STATE_FILE=".claude/multi-agent-swarm.local.md"

# 无活跃 swarm 时快速退出
if [[ ! -f "$SWARM_STATE_FILE" ]]; then
  exit 0
fi

# 解析 frontmatter
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$SWARM_STATE_FILE")

# 提取配置
COORDINATOR_SESSION=$(echo "$FRONTMATTER" | grep '^coordinator_session:' | sed 's/coordinator_session: *//' | sed 's/^"\(.*\)"$/\1/')
AGENT_NAME=$(echo "$FRONTMATTER" | grep '^agent_name:' | sed 's/agent_name: *//' | sed 's/^"\(.*\)"$/\1/')
TASK_NUMBER=$(echo "$FRONTMATTER" | grep '^task_number:' | sed 's/task_number: *//' | sed 's/^"\(.*\)"$/\1/')
PR_NUMBER=$(echo "$FRONTMATTER" | grep '^pr_number:' | sed 's/pr_number: *//' | sed 's/^"\(.*\)"$/\1/')
ENABLED=$(echo "$FRONTMATTER" | grep '^enabled:' | sed 's/enabled: *//')

# 检查是否已启用
if [[ "$ENABLED" != "true" ]]; then
  exit 0
fi

# 向协调者发送通知
NOTIFICATION="🤖 代理 ${AGENT_NAME}（Task ${TASK_NUMBER}，PR #${PR_NUMBER}）已空闲。"

if tmux has-session -t "$COORDINATOR_SESSION" 2>/dev/null; then
  tmux send-keys -t "$COORDINATOR_SESSION" "$NOTIFICATION" Enter
  sleep 0.5
  tmux send-keys -t "$COORDINATOR_SESSION" Enter
fi

exit 0
```

**关键模式：**
1. **快速退出**（第 7-9 行）：文件不存在时立即返回
2. **字段提取**（第 11-17 行）：解析各 frontmatter 字段
3. **启用检查**（第 19-21 行）：遵守 enabled 标志
4. **基于设置的操作**（第 23-29 行）：使用 coordinator_session 发送通知

### 创建方式

**文件：** `commands/launch-swarm.md`

在 swarm 启动期间通过以下方式创建设置文件：

```bash
cat > "$WORKTREE_PATH/.claude/multi-agent-swarm.local.md" <<EOF
---
agent_name: $AGENT_NAME
task_number: $TASK_ID
pr_number: TBD
coordinator_session: $COORDINATOR_SESSION
enabled: true
dependencies: [$DEPENDENCIES]
additional_instructions: "$EXTRA_INSTRUCTIONS"
---

# Task: $TASK_DESCRIPTION

$TASK_DETAILS
EOF
```

### 更新方式

PR 创建后更新 PR 编号：

```bash
# 更新 pr_number 字段
sed "s/^pr_number: .*/pr_number: $PR_NUM/" \
  ".claude/multi-agent-swarm.local.md" > temp.md
mv temp.md ".claude/multi-agent-swarm.local.md"
```

## ralph-loop 插件

### 设置文件结构

**.claude/ralph-loop.local.md：**

```markdown
---
iteration: 1
max_iterations: 10
completion_promise: "所有测试通过且构建成功"
started_at: "2025-01-15T14:30:00Z"
---

修复项目中的所有 linting 错误。
每次修复后确保测试通过。
将所有需要的变更记录到 CLAUDE.md 中。
```

### 使用方式

**文件：** `hooks/stop-hook.sh`

**用途：** 阻止会话退出，并将 Claude 的输出作为新输入循环反馈

**实现：**

```bash
#!/bin/bash
set -euo pipefail

RALPH_STATE_FILE=".claude/ralph-loop.local.md"

# 无活跃循环时快速退出
if [[ ! -f "$RALPH_STATE_FILE" ]]; then
  exit 0
fi

# 解析 frontmatter
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$RALPH_STATE_FILE")

# 提取配置
ITERATION=$(echo "$FRONTMATTER" | grep '^iteration:' | sed 's/iteration: *//')
MAX_ITERATIONS=$(echo "$FRONTMATTER" | grep '^max_iterations:' | sed 's/max_iterations: *//')
COMPLETION_PROMISE=$(echo "$FRONTMATTER" | grep '^completion_promise:' | sed 's/completion_promise: *//' | sed 's/^"\(.*\)"$/\1/')

# 检查最大迭代次数
if [[ $MAX_ITERATIONS -gt 0 ]] && [[ $ITERATION -ge $MAX_ITERATIONS ]]; then
  echo "🛑 Ralph 循环：已达到最大迭代次数（$MAX_ITERATIONS）。"
  rm "$RALPH_STATE_FILE"
  exit 0
fi

# 获取记录并检查完成承诺
TRANSCRIPT_PATH=$(echo "$HOOK_INPUT" | jq -r '.transcript_path')
LAST_OUTPUT=$(grep '"role":"assistant"' "$TRANSCRIPT_PATH" | tail -1 | jq -r '.message.content | map(select(.type == "text")) | map(.text) | join("\n")')

# 检查是否完成
if [[ "$COMPLETION_PROMISE" != "null" ]] && [[ -n "$COMPLETION_PROMISE" ]]; then
  PROMISE_TEXT=$(echo "$LAST_OUTPUT" | perl -0777 -pe 's/.*?<promise>(.*?)<\/promise>.*/$1/s; s/^\s+|\s+$//g')

  if [[ "$PROMISE_TEXT" = "$COMPLETION_PROMISE" ]]; then
    echo "✅ Ralph 循环：检测到完成信号"
    rm "$RALPH_STATE_FILE"
    exit 0
  fi
fi

# 继续循环——递增迭代次数
NEXT_ITERATION=$((ITERATION + 1))

# 从 markdown 正文提取提示词
PROMPT_TEXT=$(awk '/^---$/{i++; next} i>=2' "$RALPH_STATE_FILE")

# 更新迭代计数器
TEMP_FILE="${RALPH_STATE_FILE}.tmp.$$"
sed "s/^iteration: .*/iteration: $NEXT_ITERATION/" "$RALPH_STATE_FILE" > "$TEMP_FILE"
mv "$TEMP_FILE" "$RALPH_STATE_FILE"

# 阻止退出并反馈提示词
jq -n \
  --arg prompt "$PROMPT_TEXT" \
  --arg msg "🔄 Ralph 第 $NEXT_ITERATION 次迭代" \
  '{
    "decision": "block",
    "reason": $prompt,
    "systemMessage": $msg
  }'

exit 0
```

**关键模式：**
1. **快速退出**（第 7-9 行）：未激活时跳过
2. **迭代追踪**（第 11-20 行）：计数并强制最大迭代次数
3. **承诺检测**（第 25-33 行）：在输出中检查完成信号
4. **提示词提取**（第 38 行）：将 markdown 正文读取为下一条提示词
5. **状态更新**（第 40-43 行）：原子方式递增迭代次数
6. **循环继续**（第 45-53 行）：阻止退出并反馈提示词

### 创建方式

**文件：** `scripts/setup-ralph-loop.sh`

```bash
#!/bin/bash
PROMPT="$1"
MAX_ITERATIONS="${2:-0}"
COMPLETION_PROMISE="${3:-}"

# 创建状态文件
cat > ".claude/ralph-loop.local.md" <<EOF
---
iteration: 1
max_iterations: $MAX_ITERATIONS
completion_promise: "$COMPLETION_PROMISE"
started_at: "$(date -Iseconds)"
---

$PROMPT
EOF

echo "Ralph 循环已初始化：.claude/ralph-loop.local.md"
```

## 模式对比

| 特性 | multi-agent-swarm | ralph-loop |
|------|-------------------|------------|
| **文件** | `.claude/multi-agent-swarm.local.md` | `.claude/ralph-loop.local.md` |
| **用途** | 代理协调状态 | 循环迭代状态 |
| **Frontmatter** | 代理元数据 | 循环配置 |
| **正文** | 任务分配 | 循环用提示词 |
| **更新** | PR 编号、状态 | 迭代计数器 |
| **删除** | 手动或完成时 | 循环退出时 |
| **Hook** | Stop（通知） | Stop（循环控制） |

## 真实插件的最佳实践

### 1. 快速退出模式

两个插件都优先检查文件是否存在：

```bash
if [[ ! -f "$STATE_FILE" ]]; then
  exit 0  # 未激活
fi
```

**原因：** 避免插件未配置时出错，并提升性能。

### 2. Enabled 标志

两个插件都使用 `enabled` 字段进行显式控制：

```yaml
enabled: true
```

**原因：** 无需删除文件即可临时停用。

### 3. 原子更新

两个插件都使用临时文件 + 原子移动：

```bash
TEMP_FILE="${FILE}.tmp.$$"
sed "s/^field: .*/field: $NEW_VALUE/" "$FILE" > "$TEMP_FILE"
mv "$TEMP_FILE" "$FILE"
```

**原因：** 防止进程中断时文件损坏。

### 4. 引号处理

两个插件都去除 YAML 值的外围引号：

```bash
sed 's/^"\(.*\)"$/\1/'
```

**原因：** YAML 允许 `field: value` 和 `field: "value"` 两种写法。

### 5. 错误处理

两个插件都能优雅地处理缺失/损坏的文件：

```bash
if [[ ! -f "$FILE" ]]; then
  exit 0  # 无错误，只是未配置
fi

if [[ -z "$CRITICAL_FIELD" ]]; then
  echo "设置文件损坏" >&2
  rm "$FILE"  # 清理
  exit 0
fi
```

**原因：** 优雅失败而非崩溃。

## 应避免的反模式

### 硬编码路径

```bash
# 错误
FILE="/Users/alice/.claude/my-plugin.local.md"

# 正确
FILE=".claude/my-plugin.local.md"
```

### 未加引号的变量

```bash
# 错误
echo $VALUE

# 正确
echo "$VALUE"
```

### 非原子更新

```bash
# 错误：中断时可能损坏文件
sed -i "s/field: .*/field: $VALUE/" "$FILE"

# 正确：原子操作
TEMP_FILE="${FILE}.tmp.$$"
sed "s/field: .*/field: $VALUE/" "$FILE" > "$TEMP_FILE"
mv "$TEMP_FILE" "$FILE"
```

### 无默认值

```bash
# 正确：提供默认值
MAX=${MAX:-10}
if [[ $MAX -gt 100 ]]; then
  MAX=100
fi
```

## 总结

真实插件使用 `.claude/plugin-name.local.md` 实现灵活的设置管理：

1. **每个插件一个文件**：`.claude/plugin-name.local.md`
2. **YAML frontmatter 存储配置**：结构化、易解析
3. **Markdown 正文作说明**：帮助用户理解配置
4. **bash hook 读取设置**：驱动动态行为
5. **命令引导创建**：`/setup` 命令简化配置流程
6. **添加到 .gitignore**：保护用户私有配置

这个模式使插件既灵活又易用，用户无需了解复杂配置格式。