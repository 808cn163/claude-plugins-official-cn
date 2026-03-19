# 简单命令示例

常见使用场景的基础斜杠命令模式。

**重要提示：** 以下所有示例均以给 Claude（agent）的指令形式编写，而非写给用户的消息。命令告诉 Claude 该做什么，而不是告诉用户会发生什么。

## 示例一：代码审查命令

**文件：** `.claude/commands/review.md`

```markdown
---
description: 审查代码质量与问题
allowed-tools: Read, Bash(git:*)
---

审查此仓库的代码，检查以下方面：

1. **代码质量：**
   - 可读性与可维护性
   - 风格与格式一致性
   - 适当的抽象层次

2. **潜在问题：**
   - 逻辑错误或缺陷
   - 未处理的边界情况
   - 性能问题

3. **最佳实践：**
   - 设计模式是否正确使用
   - 是否有错误处理
   - 文档是否充分

提供带文件和行号引用的具体反馈。
```

**用法：**
```
> /review
```

---

## 示例二：安全审查命令

**文件：** `.claude/commands/security-review.md`

```markdown
---
description: 审查代码安全漏洞
allowed-tools: Read, Grep
model: sonnet
---

执行全面安全审查，检查：

**常见漏洞：**
- SQL 注入风险
- 跨站脚本（XSS）
- 认证/授权问题
- 不安全的数据处理
- 硬编码的密钥或凭据

**安全最佳实践：**
- 是否有输入验证
- 输出编码是否正确
- 是否使用安全默认值
- 错误消息是否安全
- 日志是否规范（无敏感数据）

对于发现的每个问题：
- 文件和行号
- 严重程度（严重/高/中/低）
- 漏洞描述
- 建议的修复方案

按严重程度对问题进行优先排序。
```

**用法：**
```
> /security-review
```

---

## 示例三：带文件参数的测试命令

**文件：** `.claude/commands/test-file.md`

```markdown
---
description: 为特定文件运行测试
argument-hint: [test-file]
allowed-tools: Bash(npm:*), Bash(jest:*)
---

为 $1 运行测试：

测试执行：!`npm test $1`

分析结果：
- 通过/失败的测试
- 代码覆盖率
- 性能问题
- 不稳定的测试

如果发现失败，根据错误消息提供修复建议。
```

**用法：**
```
> /test-file src/utils/helpers.test.ts
```

---

## 示例四：文档生成器

**文件：** `.claude/commands/document.md`

```markdown
---
description: 为文件生成文档
argument-hint: [source-file]
---

为 @$1 生成全面文档

包含以下内容：

**概述：**
- 目的和职责
- 主要功能
- 依赖关系

**API 文档：**
- 函数/方法签名
- 带类型的参数描述
- 带类型的返回值
- 抛出的异常/错误

**使用示例：**
- 基本用法
- 常用模式
- 边界情况

**实现说明：**
- 算法复杂度
- 性能注意事项
- 已知限制

格式化为适合项目文档的 Markdown。
```

**用法：**
```
> /document src/api/users.ts
```

---

## 示例五：Git 状态摘要

**文件：** `.claude/commands/git-status.md`

```markdown
---
description: 汇总 Git 仓库状态
allowed-tools: Bash(git:*)
---

仓库状态摘要：

**当前分支：** !`git branch --show-current`

**状态：** !`git status --short`

**最近提交：** !`git log --oneline -5`

**远程状态：** !`git fetch && git status -sb`

提供：
- 变更摘要
- 建议的后续操作
- 任何警告或问题
```

**用法：**
```
> /git-status
```

---

## 示例六：部署命令

**文件：** `.claude/commands/deploy.md`

```markdown
---
description: 部署到指定环境
argument-hint: [environment] [version]
allowed-tools: Bash(kubectl:*), Read
---

将版本 $2 部署到 $1 环境

**部署前检查：**
1. 验证 $1 配置是否存在
2. 检查版本 $2 是否有效
3. 验证集群可达性：!`kubectl cluster-info`

**部署步骤：**
1. 将部署清单更新为版本 $2
2. 将配置应用到 $1
3. 监控部署状态
4. 验证 Pod 健康状态
5. 运行冒烟测试

**回滚计划：**
记录当前版本，以备出现问题时回滚。

是否继续部署？（yes/no）
```

**用法：**
```
> /deploy staging v1.2.3
```

---

## 示例七：文件对比命令

**文件：** `.claude/commands/compare-files.md`

```markdown
---
description: 对比两个文件
argument-hint: [file1] [file2]
---

对比 @$1 与 @$2

**分析内容：**

1. **差异：**
   - 新增行
   - 删除行
   - 修改行

2. **功能变更：**
   - 破坏性变更
   - 新功能
   - Bug 修复
   - 重构

3. **影响：**
   - 受影响的组件
   - 其他地方需要的更新
   - 迁移要求

4. **建议：**
   - 代码审查重点区域
   - 测试要求
   - 需要更新的文档

以结构化对比报告的形式呈现。
```

**用法：**
```
> /compare-files src/old-api.ts src/new-api.ts
```

---

## 示例八：快速修复命令

**文件：** `.claude/commands/quick-fix.md`

```markdown
---
description: 快速修复常见问题
argument-hint: [issue-description]
model: haiku
---

快速修复：$ARGUMENTS

**方法：**
1. 识别问题
2. 找到相关代码
3. 提出修复方案
4. 解释解决方案

重点关注：
- 简单直接的解决方案
- 最小化变更
- 遵循现有模式
- 不引入破坏性变更

提供带文件路径和行号的代码变更。
```

**用法：**
```
> /quick-fix button not responding to clicks
> /quick-fix typo in error message
```

---

## 示例九：研究命令

**文件：** `.claude/commands/research.md`

```markdown
---
description: 研究某个主题的最佳实践
argument-hint: [topic]
model: sonnet
---

研究以下主题的最佳实践：$ARGUMENTS

**涵盖内容：**

1. **现状：**
   - 我们目前如何处理此问题
   - 现有实现

2. **行业标准：**
   - 常用模式
   - 推荐方法
   - 工具与库

3. **对比：**
   - 我们的方法与标准的对比
   - 差距或需要改进的地方
   - 迁移注意事项

4. **建议：**
   - 具体可操作项
   - 优先级与工作量估算
   - 实施资源

基于研究提供可操作的指导。
```

**用法：**
```
> /research error handling in async operations
> /research API authentication patterns
```

---

## 示例十：代码解释命令

**文件：** `.claude/commands/explain.md`

```markdown
---
description: 解释代码工作原理
argument-hint: [file-or-function]
---

详细解释 @$1

**解释结构：**

1. **概述：**
   - 它做什么
   - 为什么存在
   - 在系统中的位置

2. **逐步说明：**
   - 逐行解析
   - 关键算法或逻辑
   - 重要细节

3. **输入与输出：**
   - 参数与类型
   - 返回值
   - 副作用

4. **边界情况：**
   - 错误处理
   - 特殊情况
   - 限制

5. **使用示例：**
   - 如何调用
   - 常用模式
   - 集成点

以适合初级工程师的程度进行解释。
```

**用法：**
```
> /explain src/utils/cache.ts
> /explain AuthService.login
```

---

## 关键模式

### 模式一：只读分析

```markdown
---
allowed-tools: Read, Grep
---

分析但不修改……
```

**适用于：** 代码审查、文档生成、分析

### 模式二：Git 操作

```markdown
---
allowed-tools: Bash(git:*)
---

!`git status`
分析并建议……
```

**适用于：** 仓库状态、提交分析

### 模式三：单参数

```markdown
---
argument-hint: [target]
---

处理 $1……
```

**适用于：** 文件操作、定向操作

### 模式四：多参数

```markdown
---
argument-hint: [source] [target] [options]
---

将 $1 处理为 $2，选项为 $3……
```

**适用于：** 工作流、部署、对比

### 模式五：快速执行

```markdown
---
model: haiku
---

快速简单的任务……
```

**适用于：** 简单、重复性的命令

### 模式六：文件对比

```markdown
对比 @$1 与 @$2……
```

**适用于：** 差异分析、迁移规划

### 模式七：上下文收集

```markdown
---
allowed-tools: Bash(git:*), Read
---

上下文：!`git status`
文件：@file1 @file2

分析……
```

**适用于：** 基于充分信息的决策

## 编写简单命令的技巧

1. **从基础开始：** 单一职责，目的明确
2. **逐步增加复杂度：** 先不加 frontmatter
3. **增量测试：** 逐一验证每个功能
4. **使用描述性名称：** 命令名称应能表明用途
5. **说明参数：** 始终使用 argument-hint
6. **提供示例：** 在注释中展示用法
7. **处理错误：** 考虑参数或文件缺失的情况
