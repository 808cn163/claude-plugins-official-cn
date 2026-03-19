---
name: command-development
description: 当用户询问「创建斜杠命令」、「添加命令」、「编写自定义命令」、「定义命令参数」、「使用命令 frontmatter」、「组织命令」、「创建带文件引用的命令」、「交互式命令」、「在命令中使用 AskUserQuestion」，或需要关于斜杠命令结构、YAML frontmatter 字段、动态参数、命令中的 bash 执行、用户交互模式，或 Claude Code 命令开发最佳实践的指导时，使用此技能。
version: 0.2.0
---

# Claude Code 的命令开发

> **注意：** `.claude/commands/` 目录是旧版格式。对于新技能，请使用 `.claude/skills/<name>/SKILL.md` 目录格式。两者加载方式完全相同——唯一区别是文件布局。首选格式请参阅 `skill-development` 技能。

## 概述

斜杠命令是以 Markdown 文件形式定义的常用提示，Claude 在交互会话中执行这些命令。掌握命令结构、frontmatter 选项和动态特性，能够创建强大、可复用的工作流。

**核心概念：**

- 命令采用 Markdown 文件格式
- 使用 YAML frontmatter 进行配置
- 支持动态参数和文件引用
- 支持 Bash 执行以获取上下文
- 命令组织与命名空间

## 命令基础

### 什么是斜杠命令？

斜杠命令是一个包含提示内容的 Markdown 文件，Claude 在被调用时执行。命令提供：

- **可复用性**：定义一次，反复使用
- **一致性**：标准化常见工作流
- **可共享性**：在团队或项目间分发
- **高效性**：快速访问复杂提示

### 关键：命令是写给 Claude 的指令

**命令是供 agent 使用的，不是供人类阅读的。**

当用户调用 `/command-name` 时，命令内容成为 Claude 的指令。将命令写成给 Claude 的指令，说明它应该做什么，而不是写给用户的消息。

**正确方式（给 Claude 的指令）：**

```markdown
审查此代码是否存在安全漏洞，包括：

- SQL 注入
- XSS 攻击
- 认证问题

提供具体的行号和严重程度评级。
```

**错误方式（写给用户的消息）：**

```markdown
此命令将审查你的代码是否存在安全问题。
你将收到一份包含漏洞详情的报告。
```

第一个示例告诉 Claude 该做什么。第二个告诉用户将发生什么，但没有给 Claude 任何指令。始终使用第一种方式。

### 命令位置

**项目命令**（与团队共享）：

- 位置：`.claude/commands/`
- 范围：在特定项目中可用
- 标签：在 `/help` 中显示为「(project)」
- 用于：团队工作流、项目特定任务

**个人命令**（随处可用）：

- 位置：`~/.claude/commands/`
- 范围：在所有项目中可用
- 标签：在 `/help` 中显示为「(user)」
- 用于：个人工作流、跨项目工具

**插件命令**（与插件捆绑）：

- 位置：`plugin-name/commands/`
- 范围：安装插件后可用
- 标签：在 `/help` 中显示为「(plugin-name)」
- 用于：插件专属功能

## 文件格式

### 基本结构

命令是扩展名为 `.md` 的 Markdown 文件：

```
.claude/commands/
├── review.md
├── test.md
└── deploy.md
```

**简单命令：**

```markdown
审查此代码是否存在安全漏洞，包括：

- SQL 注入
- XSS 攻击
- 认证绕过
- 不安全的数据处理
```

基本命令无需 frontmatter。

### 带 YAML Frontmatter

```markdown
---
description: 审查代码的安全问题
allowed-tools: Read, Grep, Bash(git:*)
model: sonnet
---

审查此代码是否存在安全漏洞……
```

## YAML Frontmatter 字段

### description

**用途：** 在 `/help` 中显示的简短描述
**类型：** 字符串
**默认值：** 命令提示的第一行

**最佳实践：** 清晰、可操作的描述（60 个字符以内）

### allowed-tools

**用途：** 指定命令可使用的工具
**类型：** 字符串或数组
**默认值：** 继承自当前对话

**模式：**
- `Read, Write, Edit` - 指定工具
- `Bash(git:*)` - 仅允许 git 命令的 Bash
- `*` - 所有工具（极少需要）

### model

**用途：** 指定命令执行时使用的模型
**类型：** 字符串（sonnet、opus、haiku）
**默认值：** 继承自当前对话

**使用场景：** `haiku` 用于快速命令，`sonnet` 用于标准工作流，`opus` 用于复杂分析

### argument-hint

**用途：** 说明预期参数，用于自动补全
**类型：** 字符串

```yaml
argument-hint: [pr-number] [priority] [assignee]
```

### disable-model-invocation

**用途：** 防止 SlashCommand 工具以编程方式调用命令
**类型：** 布尔值
**默认值：** false

**使用时机：** 命令仅应手动调用时

## 动态参数

### 使用 $ARGUMENTS

将所有参数作为单个字符串捕获：

```markdown
---
description: 按编号修复问题
argument-hint: [issue-number]
---

按照我们的编码规范和最佳实践修复问题 #$ARGUMENTS。
```

### 使用位置参数

使用 `$1`、`$2`、`$3` 等捕获单个参数：

```markdown
---
description: 审查 PR，指定优先级和负责人
argument-hint: [pr-number] [priority] [assignee]
---

审查 pull request #$1，优先级为 $2。
审查完成后，分配给 $3 进行跟进。
```

## 文件引用

### 使用 @ 语法

在命令中包含文件内容：

```markdown
---
description: 审查特定文件
argument-hint: [file-path]
---

审查 @$1，检查以下方面：
- 代码质量
- 最佳实践
- 潜在缺陷
```

### 多文件引用

```markdown
对比 @src/old-version.js 与 @src/new-version.js

识别：
- 破坏性变更
- 新功能
- Bug 修复
```

## 命令中的 Bash 执行

命令可在处理前内联执行 bash 命令，动态收集上下文。

**使用时机：**
- 包含动态上下文（git 状态、环境变量等）
- 获取项目/仓库状态
- 构建上下文感知的工作流

**实现细节：** 完整语法、示例和最佳实践，请参阅 `references/plugin-features-reference.md` 中关于 bash 执行的章节。

## 命令组织

### 扁平结构

```
.claude/commands/
├── build.md
├── test.md
└── deploy.md
```

**使用时机：** 5-15 个命令，无明确分类

### 命名空间结构

```
.claude/commands/
├── ci/
│   ├── build.md
│   └── test.md
├── git/
│   └── pr.md
└── docs/
    └── generate.md
```

**使用时机：** 15 个以上命令，有明确分类

## 最佳实践

### 命令设计

1. **单一职责：** 一个命令，一个任务
2. **清晰描述：** 在 `/help` 中一目了然
3. **明确依赖：** 需要时使用 `allowed-tools`
4. **说明参数：** 始终提供 `argument-hint`
5. **一致命名：** 使用动词-名词模式（review-pr、fix-issue）

### 参数处理

1. **验证参数：** 在提示中检查必填参数
2. **提供默认值：** 参数缺失时建议默认值
3. **说明格式：** 解释预期的参数格式
4. **处理边界情况：** 考虑参数缺失或无效的情况

### Bash 命令

1. **限制范围：** 使用 `Bash(git:*)` 而非 `Bash(*)`
2. **安全命令：** 避免破坏性操作
3. **处理错误：** 考虑命令失败的情况
4. **保持快速：** 长时间运行的命令会降低调用速度

### 文档

1. **添加注释：** 解释复杂逻辑
2. **提供示例：** 在注释中展示用法
3. **列出要求：** 记录依赖项
4. **版本命令：** 记录破坏性变更

```markdown
---
description: 将应用部署到环境
argument-hint: [environment] [version]
---

<!--
用法：/deploy [staging|production] [version]
要求：已配置 AWS 凭证
示例：/deploy staging v1.2.3
-->

将应用的 $2 版本部署到 $1 环境……
```

## 常用模式

### 审查模式

```markdown
---
description: 审查代码变更
allowed-tools: Read, Bash(git:*)
---

已变更文件：!`git diff --name-only`

对每个文件进行审查：
1. 代码质量与风格
2. 潜在缺陷或问题
3. 测试覆盖率
4. 文档需求

为每个文件提供具体反馈。
```

### 测试模式

```markdown
---
description: 为特定文件运行测试
argument-hint: [test-file]
allowed-tools: Bash(npm:*)
---

运行测试：!`npm test $1`

分析结果并为失败项提供修复建议。
```

### 文档模式

```markdown
---
description: 为文件生成文档
argument-hint: [source-file]
---

为 @$1 生成全面文档，包括：
- 函数/类描述
- 参数文档
- 返回值描述
- 使用示例
- 边界情况与错误
```

## 故障排除

**命令未显示：**
- 检查文件是否在正确目录
- 验证 `.md` 扩展名是否存在
- 确保是有效的 Markdown 格式
- 重启 Claude