# 命令 Frontmatter 参考

斜杠命令 YAML frontmatter 字段的完整参考。

## Frontmatter 概述

YAML frontmatter 是命令文件开头的可选元数据：

```markdown
---
description: 简短描述
allowed-tools: Read, Write
model: sonnet
argument-hint: [arg1] [arg2]
---

命令提示词内容……
```

所有字段均为可选。不含任何 frontmatter 的命令同样可以正常运行。

## 字段规格说明

### description

**类型：** 字符串
**必填：** 否
**默认值：** 命令提示词的第一行
**建议最大长度：** 约 60 个字符（用于 `/help` 显示）

**用途：** 描述命令的功能，显示在 `/help` 输出中

**示例：**
```yaml
description: 审查代码是否存在安全问题
```
```yaml
description: 部署到预发布环境
```
```yaml
description: 生成 API 文档
```

**最佳实践：**
- 保持在 60 个字符以内，确保显示整洁
- 以动词开头（审查、部署、生成）
- 具体说明命令的功能
- 避免冗余的「命令」或「斜杠命令」字样

**好的示例：**
- ✅「审查 PR 的代码质量和安全性」
- ✅「将应用部署到指定环境」
- ✅「生成全面的 API 文档」

**不好的示例：**
- ❌「此命令用于审查 PR」（不必要的「此命令」）
- ❌「审查」（过于模糊）
- ❌「一个用于审查 PR 代码质量、安全问题和最佳实践的命令」（过长）

### allowed-tools

**类型：** 字符串或字符串数组
**必填：** 否
**默认值：** 继承自会话权限

**用途：** 限制或指定命令可使用的工具

**格式：**

**单个工具：**
```yaml
allowed-tools: Read
```

**多个工具（逗号分隔）：**
```yaml
allowed-tools: Read, Write, Edit
```

**多个工具（数组）：**
```yaml
allowed-tools:
  - Read
  - Write
  - Bash(git:*)
```

**工具模式：**

**指定工具：**
```yaml
allowed-tools: Read, Grep, Edit
```

**Bash 带命令过滤器：**
```yaml
allowed-tools: Bash(git:*)           # 仅允许 git 命令
allowed-tools: Bash(npm:*)           # 仅允许 npm 命令
allowed-tools: Bash(docker:*)        # 仅允许 docker 命令
```

**所有工具（不推荐）：**
```yaml
allowed-tools: "*"
```

**使用场景：**

1. **安全性：** 将命令限制为安全操作
   ```yaml
   allowed-tools: Read, Grep  # 只读命令
   ```

2. **清晰度：** 记录所需工具
   ```yaml
   allowed-tools: Bash(git:*), Read
   ```

3. **Bash 执行：** 启用 bash 命令输出
   ```yaml
   allowed-tools: Bash(git status:*), Bash(git diff:*)
   ```

**最佳实践：**
- 尽可能进行限制
- 对 Bash 使用命令过滤器（如 `git:*` 而非 `*`）
- 仅在与会话权限不同时指定
- 说明为何需要特定工具

### model

**类型：** 字符串
**必填：** 否
**默认值：** 继承自会话
**可选值：** `sonnet`、`opus`、`haiku`

**用途：** 指定执行命令所使用的 Claude 模型

**示例：**
```yaml
model: haiku    # 快速、高效，适合简单任务
```
```yaml
model: sonnet   # 性能均衡（默认）
```
```yaml
model: opus     # 最强能力，适合复杂任务
```

**使用场景：**

**使用 `haiku` 的场景：**
- 简单、规律性的命令
- 需要快速执行
- 低复杂度任务
- 频繁调用

```yaml
---
description: 格式化代码文件
model: haiku
---
```

**使用 `sonnet` 的场景：**
- 标准命令（默认）
- 速度与质量均衡
- 最常见的使用场景

```yaml
---
description: 审查代码变更
model: sonnet
---
```

**使用 `opus` 的场景：**
- 复杂分析
- 架构决策
- 深度代码理解
- 关键任务

```yaml
---
description: 分析系统架构
model: opus
---
```

**最佳实践：**
- 无特殊需求时省略
- 有条件时使用 `haiku` 以提高速度
- 将 `opus` 保留用于真正复杂的任务
- 测试不同模型以找到合适的平衡点

### argument-hint

**类型：** 字符串
**必填：** 否
**默认值：** 无

**用途：** 为用户和自动补全记录预期参数

**格式：**
```yaml
argument-hint: [arg1] [arg2] [optional-arg]
```

**示例：**

**单个参数：**
```yaml
argument-hint: [pr-number]
```

**多个必填参数：**
```yaml
argument-hint: [environment] [version]
```

**可选参数：**
```yaml
argument-hint: [file-path] [options]
```

**描述性名称：**
```yaml
argument-hint: [source-branch] [target-branch] [commit-message]
```

**最佳实践：**
- 每个参数使用方括号 `[]`
- 使用描述性名称（而非 `arg1`、`arg2`）
- 在 description 中说明可选与必填的区别
- 顺序与命令中的位置参数一致
- 简洁但清晰

**按模式分类的示例：**

**简单命令：**
```yaml
---
description: 按编号修复问题
argument-hint: [issue-number]
---

修复 Issue #$1……
```

**多参数：**
```yaml
---
description: 部署到环境
argument-hint: [app-name] [environment] [version]
---

将 $1 部署到 $2，使用版本 $3……
```

**带选项：**
```yaml
---
description: 带选项运行测试
argument-hint: [test-pattern] [options]
---

运行匹配 $1 的测试，选项：$2
```

### disable-model-invocation

**类型：** 布尔值
**必填：** 否
**默认值：** false

**用途：** 防止 SlashCommand 工具以编程方式调用命令

**示例：**
```yaml
disable-model-invocation: true
```

**使用场景：**

1. **仅手动命令：** 需要用户判断的命令
   ```yaml
   ---
   description: 批准部署到生产环境
   disable-model-invocation: true
   ---
   ```

2. **破坏性操作：** 具有不可逆效果的命令
   ```yaml
   ---
   description: 删除所有测试数据
   disable-model-invocation: true
   ---
   ```

3. **交互式工作流：** 需要用户输入的命令
   ```yaml
   ---
   description: 引导完成设置向导
   disable-model-invocation: true
   ---
   ```

**默认行为（false）：**
- 命令可通过 SlashCommand 工具访问
- Claude 可以以编程方式调用
- 仍然可以手动调用

**设为 true 时：**
- 命令只能由用户输入 `/command` 触发
- 不可通过 SlashCommand 工具使用
- 对敏感操作更安全

**最佳实践：**
- 谨慎使用（会限制 Claude 的自主性）
- 在命令注释中说明原因
- 如果命令始终需要手动执行，考虑其存在的必要性

## 完整示例

### 最简命令

无需 frontmatter：

```markdown
审查此代码的常见问题并提出改进建议。
```

### 简单命令

仅含 description：

```markdown
---
description: 审查代码问题
---

审查此代码的常见问题并提出改进建议。
```

### 标准命令

含 description 和工具：

```markdown
---
description: 审查 Git 变更
allowed-tools: Bash(git:*), Read
---

当前变更：!`git diff --name-only`

审查每个变更文件，关注：
- 代码质量
- 潜在缺陷
- 最佳实践
```

### 复杂命令

包含所有常用字段：

```markdown
---
description: 将应用部署到环境
argument-hint: [app-name] [environment] [version]
allowed-tools: Bash(kubectl:*), Bash(helm:*), Read
model: sonnet
---

将 $1 部署到 $2 环境，使用版本 $3

部署前检查：
- 验证 $2 配置
- 检查集群状态：!`kubectl cluster-info`
- 验证版本 $3 是否存在

按照部署手册继续执行部署。
```

### 仅手动命令

限制调用方式：

```markdown
---
description: 批准生产部署
argument-hint: [deployment-id]
disable-model-invocation: true
allowed-tools: Bash(gh:*)
---

<!--
需要手动批准
此命令需要人工判断，不能自动化执行。
-->

审查部署 $1 以进行生产批准：

部署详情：!`gh api /deployments/$1`

验证：
- 所有测试已通过
- 安全扫描结果干净
- 相关方已批准
- 回滚计划已准备就绪

输入「APPROVED」确认部署。
```

## 验证

### 常见错误

**YAML 语法无效：**
```yaml
---
description: 缺少引号
allowed-tools: Read, Write
model: sonnet
---  # ❌ 上方缺少结束引号
```

**修复：** 验证 YAML 语法

**工具规格错误：**
```yaml
allowed-tools: Bash  # ❌ 缺少命令过滤器
```

**修复：** 使用 `Bash(git:*)` 格式

**无效的模型名称：**
```yaml
model: gpt4  # ❌ 非有效的 Claude 模型
```

**修复：** 使用 `sonnet`、`opus` 或 `haiku`

### 验证检查清单

提交命令前：
- [ ] YAML 语法有效（无错误）
- [ ] description 不超过 60 个字符
- [ ] allowed-tools 使用正确格式
- [ ] 如已指定，model 为有效值
- [ ] argument-hint 与位置参数匹配
- [ ] disable-model-invocation 使用恰当

## 最佳实践总结

1. **从最简开始：** 仅在需要时添加 frontmatter
2.