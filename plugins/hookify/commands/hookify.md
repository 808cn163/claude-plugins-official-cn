---
description: 通过对话分析或明确指令创建钩子以阻止不期望的行为
argument-hint: 可选的待解决特定行为
allowed-tools: ["Read", "Write", "AskUserQuestion", "Task", "Grep", "TodoWrite", "Skill"]
---

# Hookify - 从不期望的行为创建钩子

**首先：使用 Skill 工具加载 hookify:writing-rules 技能**，以了解规则文件格式和语法。

通过分析对话或根据明确的用户指令，创建钩子规则以阻止问题行为。

## 你的任务

你将帮助用户创建 hookify 规则以阻止不期望的行为。按以下步骤操作：

### 第 1 步：收集行为信息

**如果提供了 $ARGUMENTS：**
- 用户给出了具体指令：`$ARGUMENTS`
- 仍需分析最近的对话（最后 10-15 条用户消息）以获取额外上下文
- 查找该行为发生的示例

**如果 $ARGUMENTS 为空：**
- 启动 conversation-analyzer 智能体查找问题行为
- 智能体将扫描用户提示中的沮丧信号
- 智能体将返回结构化的发现

**分析对话：**
使用 Task 工具启动 conversation-analyzer 智能体：
```
{
  "subagent_type": "general-purpose",
  "description": "分析对话中的不期望行为",
  "prompt": "你正在分析一个 Claude Code 对话，以找出用户想要阻止的行为。\n\n阅读当前对话中的用户消息并识别：\n1. 明确要求避免某事的请求（\"不要做 X\"、\"停止做 Y\"）\n2. 纠正或撤销（用户修复 Claude 的操作）\n3. 沮丧的反应（\"你为什么要做 X？\"、\"我没有要求那样做\"）\n4. 重复出现的问题（同一问题多次出现）\n\n对于发现的每个问题，提取：\n- 使用了哪个工具（Bash、Edit、Write 等）\n- 具体的模式或命令\n- 为何有问题\n- 用户陈述的原因\n\n以结构化列表形式返回发现，包含：\n- category：问题类型\n- tool：涉及哪个工具\n- pattern：要匹配的正则或字面模式\n- context：发生了什么\n- severity：high/medium/low\n\n专注于最近的问题（最后 20-30 条消息）。除非明确要求，不要回溯更早的内容。"
}
```

### 第 2 步：向用户呈现发现

收集行为（来自参数或智能体）后，使用 AskUserQuestion 向用户呈现：

**问题 1：要 hookify 哪些行为？**
- 标题："创建规则"
- multiSelect: true
- 选项：列出每个检测到的行为（最多 4 个）
  - 标签：简短描述（例如"阻止 rm -rf"）
  - 描述：为何有问题

**问题 2：对每个选中的行为，询问操作方式：**
- "这应该阻止操作还是只发出警告？"
- 选项：
  - "只警告"（action: warn——显示消息但允许继续）
  - "阻止操作"（action: block——阻止执行）

**问题 3：询问示例模式：**
- "哪些模式应该触发此规则？"
- 显示检测到的模式
- 允许用户细化或添加更多

### 第 3 步：生成规则文件

对于每个确认的行为，创建 `.claude/hookify.{规则名}.local.md` 文件：

**规则命名规范：**
- 使用 kebab-case
- 要有描述性：`block-dangerous-rm`、`warn-console-log`、`require-tests-before-stop`
- 以动作动词开头：block、warn、prevent、require

**文件格式：**
```markdown
---
name: {规则名}
enabled: true
event: {bash|file|stop|prompt|all}
pattern: {正则模式}
action: {warn|block}
---

{规则触发时显示给 Claude 的消息}
```

**action 值：**
- `warn`：显示消息但允许操作（默认）
- `block`：阻止操作或停止会话

**对于更复杂的规则（多条件）：**
```markdown
---
name: {规则名}
enabled: true
event: file
conditions:
  - field: file_path
    operator: regex_match
    pattern: \.env$
  - field: new_text
    operator: contains
    pattern: API_KEY
---

{警告消息}
```

### 第 4 步：创建文件并确认

**重要**：规则文件必须在当前工作目录的 `.claude/` 文件夹中创建，而不是插件目录。

以 Claude Code 启动时的当前工作目录作为基础路径。

1. 检查当前工作目录中是否存在 `.claude/` 目录
   - 如果不存在，先使用以下命令创建：`mkdir -p .claude`

2. 使用 Write 工具创建每个 `.claude/hookify.{name}.local.md` 文件
   - 使用相对于当前工作目录的相对路径：`.claude/hookify.{name}.local.md`
   - 路径应解析到项目的 .claude 目录，而非插件的目录

3. 向用户展示创建的内容：
   ```
   已创建 3 条 hookify 规则：
   - .claude/hookify.dangerous-rm.local.md
   - .claude/hookify.console-log.local.md
   - .claude/hookify.sensitive-files.local.md

   这些规则将在以下情况触发：
   - dangerous-rm：Bash 命令匹配 "rm -rf"
   - console-log：编辑时添加 console.log 语句
   - sensitive-files：编辑 .env 或凭据文件
   ```

4. 通过列出文件验证已在正确位置创建

5. 告知用户：**"规则立即生效——无需重启！"**

   hookify 钩子已加载，将在下一次工具调用时读取你的新规则。

## 事件类型参考

- **bash**：匹配 Bash 工具命令
- **file**：匹配 Edit、Write、MultiEdit 工具
- **stop**：匹配智能体想要停止时（用于完成检查）
- **prompt**：匹配用户提交提示时
- **all**：匹配所有事件

## 模式编写技巧

**Bash 模式：**
- 匹配危险命令：`rm\s+-rf|chmod\s+777|dd\s+if=`
- 匹配特定工具：`npm\s+install\s+|pip\s+install`

**文件模式：**
- 匹配代码模式：`console\.log\(|eval\(|innerHTML\s*=`
- 匹配文件路径：`\.env$|\.git/|node_modules/`

**Stop 模式：**
- 检查缺少的步骤：（检查转录或完成标准）

## 示例工作流

**用户说**："/hookify Don't use rm -rf without asking me first"

**你的响应**：
1. 分析：用户想要阻止 rm -rf 命令
2. 询问："我应该阻止此命令还是只向你发出警告？"
3. 用户选择："只警告"
4. 创建 `.claude/hookify.dangerous-rm.local.md`：
   ```markdown
   ---
   name: warn-dangerous-rm
   enabled: true
   event: bash
   pattern: rm\s+-rf
   ---

   ⚠️ **检测到危险的 rm 命令**

   你要求在使用 rm -rf 前收到警告。
   请验证路径是否正确。
   ```
5. 确认："已创建 hookify 规则。立即生效——试着触发它！"

## 重要说明

- **无需重启**：规则在下一次工具调用时立即生效
- **文件位置**：在项目的 `.claude/` 目录（当前工作目录）创建文件，而不是插件的 .claude/
- **正则语法**：使用 Python 正则表达式语法（原始字符串，YAML 中无需转义）
- **操作类型**：规则可以 `warn`（默认）或 `block` 操作
- **测试**：创建后立即测试规则

##