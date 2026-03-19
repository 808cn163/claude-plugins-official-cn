---
name: hook-development
description: 当用户要求「创建钩子」、「添加 PreToolUse/PostToolUse/Stop 钩子」、「验证工具调用」、「实现基于提示词的钩子」、「使用 ${CLAUDE_PLUGIN_ROOT}」、「设置事件驱动自动化」、「屏蔽危险命令」，或提及钩子事件（PreToolUse、PostToolUse、Stop、SubagentStop、SessionStart、SessionEnd、UserPromptSubmit、PreCompact、Notification）时，应使用本技能。提供创建和实现 Claude Code 插件钩子的全面指导，重点介绍高级基于提示词的钩子 API。
version: 0.1.0
---

# Claude Code 插件的钩子开发

## 概述

钩子是事件驱动的自动化脚本，在响应 Claude Code 事件时执行。使用钩子可验证操作、执行策略、添加上下文，并将外部工具集成到工作流中。

**核心能力：**
- 在执行前验证工具调用（PreToolUse）
- 响应工具结果（PostToolUse）
- 执行完成标准（Stop、SubagentStop）
- 加载项目上下文（SessionStart）
- 在整个开发生命周期中自动化工作流

## 钩子类型

### 基于提示词的钩子（推荐）

使用 LLM 驱动的决策实现上下文感知验证：

```json
{
  "type": "prompt",
  "prompt": "评估此工具调用是否合适：$TOOL_INPUT",
  "timeout": 30
}
```

**支持的事件：** Stop、SubagentStop、UserPromptSubmit、PreToolUse

**优势：**
- 基于自然语言推理的上下文感知决策
- 无需 bash 脚本的灵活评估逻辑
- 更好地处理边缘情况
- 更易于维护和扩展

### 命令钩子

执行 bash 命令进行确定性检查：

```json
{
  "type": "command",
  "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/validate.sh",
  "timeout": 60
}
```

**适用场景：**
- 快速确定性验证
- 文件系统操作
- 外部工具集成
- 对性能要求高的检查

## 钩子配置格式

### 插件 hooks.json 格式

**插件钩子**在 `hooks/hooks.json` 中使用包装格式：

```json
{
  "description": "钩子的简要说明（可选）",
  "hooks": {
    "PreToolUse": [...],
    "Stop": [...],
    "SessionStart": [...]
  }
}
```

**要点：**
- `description` 字段可选
- `hooks` 字段是包含实际钩子事件的必需包装器
- 这是**插件专用格式**

**示例：**
```json
{
  "description": "代码质量验证钩子",
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PLUGIN_ROOT}/hooks/validate.sh"
          }
        ]
      }
    ]
  }
}
```

### 设置格式（直接）

**用户设置**在 `.claude/settings.json` 中使用直接格式：

```json
{
  "PreToolUse": [...],
  "Stop": [...],
  "SessionStart": [...]
}
```

**要点：**
- 无需包装器，事件直接在顶层
- 无 description 字段
- 这是**设置格式**

**重要说明：** 以下示例展示的钩子事件结构适用于两种格式。对于插件 hooks.json，需将其包裹在 `{"hooks": {...}}` 中。

## 钩子事件

### PreToolUse

在任何工具运行前执行。用于批准、拒绝或修改工具调用。

**示例（基于提示词）：**
```json
{
  "PreToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证文件写入安全性。检查：系统路径、凭据、路径遍历、敏感内容。返回 'approve' 或 'deny'。"
        }
      ]
    }
  ]
}
```

**PreToolUse 的输出：**
```json
{
  "hookSpecificOutput": {
    "permissionDecision": "allow|deny|ask",
    "updatedInput": {"field": "modified_value"}
  },
  "systemMessage": "对 Claude 的说明"
}
```

### PostToolUse

在工具完成后执行。用于响应结果、提供反馈或记录日志。

**示例：**
```json
{
  "PostToolUse": [
    {
      "matcher": "Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "分析编辑结果中的潜在问题：语法错误、安全漏洞、破坏性变更。提供反馈。"
        }
      ]
    }
  ]
}
```

**输出行为：**
- 退出码 0：stdout 显示在对话记录中
- 退出码 2：stderr 反馈给 Claude
- systemMessage 包含在上下文中

### Stop

在主 Agent 考虑停止时执行。用于验证完整性。

**示例：**
```json
{
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证任务完成情况：测试已运行、构建成功、问题已解答。返回 'approve' 停止，或返回 'block' 加原因继续执行。"
        }
      ]
    }
  ]
}
```

**决策输出：**
```json
{
  "decision": "approve|block",
  "reason": "说明",
  "systemMessage": "附加上下文"
}
```

### SubagentStop

在子 Agent 考虑停止时执行。用于确保子 Agent 完成其任务。

与 Stop 钩子类似，但针对子 Agent。

### UserPromptSubmit

在用户提交提示词时执行。用于添加上下文、验证或屏蔽提示词。

**示例：**
```json
{
  "UserPromptSubmit": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "检查提示词是否需要安全指导。如果涉及身份验证、权限或 API 安全，返回相关警告。"
        }
      ]
    }
  ]
}
```

### SessionStart

在 Claude Code 会话开始时执行。用于加载上下文和设置环境。

**示例：**
```json
{
  "SessionStart": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/load-context.sh"
        }
      ]
    }
  ]
}
```

**特殊能力：** 使用 `$CLAUDE_ENV_FILE` 持久化环境变量：
```bash
echo "export PROJECT_TYPE=nodejs" >> "$CLAUDE_ENV_FILE"
```

完整示例请参见 `examples/load-context.sh`。

### SessionEnd

在会话结束时执行。用于清理、日志记录和状态保存。

### PreCompact

在上下文压缩前执行。用于添加需要保留的关键信息。

### Notification

在 Claude 发送通知时执行。用于响应用户通知。

## 钩子输出格式

### 标准输出（所有钩子）

```json
{
  "continue": true,
  "suppressOutput": false,
  "systemMessage": "发送给 Claude 的消息"
}
```

- `continue`：若为 false，停止处理（默认 true）
- `suppressOutput`：从对话记录中隐藏输出（默认 false）
- `systemMessage`：显示给 Claude 的消息

### 退出码

- `0` — 成功（stdout 显示在对话记录中）
- `2` — 阻断错误（stderr 反馈给 Claude）
- 其他 — 非阻断错误

## 钩子输入格式

所有钩子通过 stdin 接收 JSON，包含公共字段：

```json
{
  "session_id": "abc123",
  "transcript_path": "/path/to/transcript.txt",
  "cwd": "/current/working/dir",
  "permission_mode": "ask|allow",
  "hook_event_name": "PreToolUse"
}
```

**事件专用字段：**

- **PreToolUse/PostToolUse：** `tool_name`、`tool_input`、`tool_result`
- **UserPromptSubmit：** `user_prompt`
- **Stop/SubagentStop：** `reason`

在提示词中使用 `$TOOL_INPUT`、`$TOOL_RESULT`、`$USER_PROMPT` 等访问字段。

## 环境变量

所有命令钩子中可用：

- `$CLAUDE_PROJECT_DIR` — 项目根路径
- `$CLAUDE_PLUGIN_ROOT` — 插件目录（用于可移植路径）
- `$CLAUDE_ENV_FILE` — 仅 SessionStart 使用：在此处持久化环境变量
- `$CLAUDE_CODE_REMOTE` — 远程上下文中设置

**始终在钩子命令中使用 ${CLAUDE_PLUGIN_ROOT} 以确保可移植性：**

```json
{
  "type": "command",
  "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/validate.sh"
}
```

## 插件钩子配置

在插件中，于 `hooks/hooks.json` 中定义钩子：

```json
{
  "PreToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证文件写入安全性"
        }
      ]
    }
  ],
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证任务完成情况"
        }
      ]
    }
  ],
  "SessionStart": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/load-context.sh",
          "timeout": 10
        }
      ]
    }
  ]
}
```

插件钩子与用户钩子合并并并行运行。

## 匹配器

### 工具名称匹配

**精确匹配：**
```json
"matcher": "Write"
```

**多个工具：**
```json
"matcher": "Read|Write|Edit"
```

**通配符（所有工具）：**
```json
"matcher": "*"
```

**正则表达式模式：**
```json
"matcher": "mcp__.*__delete.*"
```

**注意：** 匹配器区分大小写。

### 常用模式

```json
// 所有 MCP 工具
"matcher": "mcp__.*"

// 特定插件的 MCP 工具
"matcher": "mcp__plugin_asana_.*"

// 所有文件操作
"matcher": "Read|Write|Edit"

// 仅 Bash 命令
"matcher": "Bash"
```

## 安全最佳实践

### 输入验证

在命令钩子中始终验证输入：

```bash
#!/bin/bash
set -euo pipefail

input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name')

# 验证工具名称格式
if [[ ! "$tool_name" =~ ^[a-zA-Z0-9_]+$ ]]; then
  echo '{"decision": "deny", "reason": "无效的工具名称"}' >&2
  exit 2
fi
```

### 路径安全

检查路径遍历和敏感文件：

```bash
file_path=$(echo "$input" | jq -r '.tool_input.file_path')

# 拒绝路径遍历
if [[ "$file_path" == *".."* ]]; then
  echo '{"decision": "deny", "reason": "检测到路径遍历"}' >&2
  exit 2
fi

# 拒绝敏感文件
if [[ "$file_path" == *".env"* ]]; then
  echo '{"decision": "deny", "reason": "敏感文件"}' >&2
  exit 2
fi
```

完整示例请参见 `examples/validate-write.sh` 和 `examples/validate-bash.sh`。

### 引用所有变量

```bash
# 正确：带引号
echo "$file_path"
cd "$CLAUDE_PROJECT_DIR"

# 错误：未加引号（注入风险）
echo $file_path
cd $CLAUDE_PROJECT_DIR
```

### 设置适当的超时

```json
{
  "type": "command",
  "command": "bash script.sh",
  "timeout": 10
}
```

**默认值：** 命令钩子（60 秒）、提示词钩子（30 秒）

## 性能注意事项

### 并行执行

所有匹配的钩子**并行**运行。设计影响：
- 钩子之间看不到彼此的输出
- 执行顺序不确定
- 设计时保持独立性

### 优化

1. 使用命令钩子进行快速确定性检查
2. 使用提示词钩子进行复杂推理
3. 将验证结果缓存在临时文件中
4. 减少热路径中的 I/O 操作

## 钩子生命周期与限制

**重要说明：** 钩子在 Claude Code 会话启动时加载。更改钩子配置需要重启 Claude Code。无法热更换钩子。

测试钩子更改步骤：
1. 编辑钩子配置或脚本
2. 退出 Claude Code 会话
3. 重启：`claude` 或 `cc`
4. 使用 `claude --debug` 测试钩子

使用 `/hooks` 命令查看当前会话中已加载的钩子。

## 调试钩子

启用调试模式：`claude --debug`

直接测试命令钩子：
```bash
echo '{"tool_name": "Write", "tool_input": {"file_path": "/test"}}' | \
  bash ${CLAUDE_PLUGIN_ROOT}/scripts/validate.sh
```

## 快速参考

### 钩子事件汇总

| 事件 | 触发时机 | 用途 |
|-------|------|------|
| PreToolUse | 工具运行前 | 验证、修改 |
| PostToolUse | 工具运行后 | 反馈、日志 |
| UserPromptSubmit | 用户输入时 | 上下文、验证 |
| Stop | Agent 停止时 | 完整性检查 |
| SubagentStop | 子 Agent 完成时 | 任务验证 |
| SessionStart | 会话开始时 | 加载上下文 |
| SessionEnd | 会话结束时 | 清理、日志 |
| PreCompact | 压缩前 | 保留上下文 |
| Notification | 用户收到通知时 | 日志、响应 |

### 最佳实践

**应当：**
- 对复杂逻辑使用基于提示词的钩子
- 使用 ${CLAUDE_PLUGIN_ROOT} 确保可移植性
- 在命令钩子中验证所有输入
- 引用所有 bash 变量
- 设置适当的超时
- 返回结构化 JSON 输出
- 充分测试钩子

**不应当：**
- 使用硬编码路径
- 不验证就信任用户输入
- 创建长时间运行的钩子
- 依赖钩子执行顺序
- 记录敏感信息

## 附加资源

- **`references/patterns.md`** — 常用钩子模式
- **`references/migration.md`** — 从基础钩子迁移到高级钩子
- **`references/advanced.md`** — 高级用例和技术
- **`examples/validate-write.sh`** — 文件写入验证示例
- **`examples/validate-bash.sh`** — Bash 命令验证示例
- **`examples/load-context.sh`** — SessionStart 上下文加载示例
- **官方文档**：https://docs.claude.com/en/docs/claude-code/hooks

## 实现工作流

1. 确定要钩入的事件（PreToolUse、Stop、SessionStart 等）
2. 在基于提示词（灵活）和命令（确定性）钩子之间做出选择
3. 在 `hooks/hooks.json` 中编写钩子配置
4. 对于命令钩子，创建钩子脚本并使用 ${CLAUDE_PLUGIN_ROOT}
5. 使用 `scripts/validate-hook-schema.sh hooks/hooks.json` 验证配置
6. 使用 `scripts/test-hook.sh` 在部署前测试钩子
7. 使用 `claude --debug` 在 Claude Code 中测试
8. 在插件 README 中记录钩子

对于大多数用例优先使用基于提示词的钩子，对于性能关键或确定性检查使用命令钩子。
