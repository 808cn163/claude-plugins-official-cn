# 高级工作流模式

复杂工作流的多步骤命令序列与组合模式。

## 概述

高级工作流将多个命令组合、协调跨调用的状态，并创建复杂的自动化序列。这些模式能够从简单的命令构建块中构建复杂功能。

## 多步骤命令模式

### 顺序工作流命令

引导用户完成多步骤流程的命令：

```markdown
---
description: 完整的 PR 审查工作流
argument-hint: [pr-number]
allowed-tools: Bash(gh:*), Read, Grep
---

# PR #$1 审查工作流

## 第一步：获取 PR 详情
!`gh pr view $1 --json title,body,author,files`

## 第二步：审查文件
变更的文件：!`gh pr diff $1 --name-only`

对每个文件：
- 检查代码质量
- 验证测试是否存在
- 审查文档

## 第三步：运行检查
测试状态：!`gh pr checks $1`

验证：
- 所有测试通过
- 无合并冲突
- CI/CD 成功

## 第四步：提供反馈

总结：
- 发现的问题（严重/次要）
- 改进建议
- 审批建议

你希望：
1. 批准 PR
2. 请求变更
3. 仅留下评论

请回复你的选择，我将帮助完成操作。
```

**关键特性：**
- 编号步骤，清晰明了
- 执行 Bash 获取上下文
- 用户输入决策点
- 后续操作建议

### 状态传递工作流

在多次调用之间维护状态的命令：

```markdown
---
description: 初始化部署工作流
allowed-tools: Write, Bash(git:*)
---

# 初始化部署

创建部署追踪文件……

当前分支：!`git branch --show-current`
最新提交：!`git log -1 --format=%H`

将部署状态保存到 `.claude/deployment-state.local.md`

状态已保存。运行 `/deploy-test` 继续。
```

**下一条命令** (`/deploy-test`)：
```markdown
---
description: 运行部署测试
allowed-tools: Read, Bash(npm:*)
---

从 `.claude/deployment-state.local.md` 读取部署状态……

运行测试：!`npm test`

将状态更新为「已测试」……

测试完成。运行 `/deploy-build` 继续。
```

**模式优势：**
- 跨命令的持久状态
- 清晰的工作流进度
- 安全检查点
- 可恢复能力

### 条件工作流分支

根据条件调整行为的命令：

```markdown
---
description: 智能部署工作流
argument-hint: [environment]
allowed-tools: Bash(git:*), Bash(npm:*), Read
---

# 部署到 $1

## 飞行前检查

分支：!`git branch --show-current`
状态：!`git status --short`

**检查条件：**

1. 分支状态：
   - 如果是 main/master：需要审批
   - 如果是功能分支：警告目标分支
   - 如果是 hotfix：快速流程

2. 测试：
   !`npm test`
   - 如果测试失败：停止——先修复测试
   - 如果测试通过：继续

3. 环境：
   - 如果 $1 = 'production'：额外验证
   - 如果 $1 = 'staging'：标准流程
   - 如果 $1 = 'dev'：最小检查

**工作流决策：**
根据上述情况，继续执行：[确定的工作流]

准备部署？（yes/no）
```

## 命令组合模式

### 命令链

设计为协同工作的命令：

```markdown
---
description: 准备代码审查
---

# 准备代码审查

运行准备序列：

1. 格式化代码：/format-code
2. 运行 lint：/lint-code
3. 运行测试：/test-all
4. 生成覆盖率：/coverage-report
5. 创建审查摘要：/review-summary

这是一个元命令。完成上述每个步骤后，
我将汇总结果并准备全面的审查材料。

开始序列……
```

**各个命令**简单明了：
- `/format-code` - 仅负责格式化
- `/lint-code` - 仅负责 lint
- `/test-all` - 仅负责测试

**组合命令**负责编排。

### 管道模式

处理前一命令输出的命令：

```markdown
---
description: 分析测试失败
---

# 分析测试失败

## 第一步：获取测试结果
（如果尚未运行，先执行 /test-all）

读取测试输出……

## 第二步：分类失败
- 不稳定测试（随机失败）
- 持续失败
- 新失败 vs 已有失败

## 第三步：优先排序
按以下标准排名：
- 影响（关键路径 vs 边界情况）
- 频率（总是失败 vs 偶尔失败）
- 工作量（快速修复 vs 重大工作）

## 第四步：生成修复计划
对每个失败：
- 根本原因假设
- 建议的修复方法
- 预估工作量

你希望我：
1. 修复最高优先级的失败
2. 为所有失败生成详细修复计划
3. 为每个失败创建 GitHub issue
```

### 并行执行模式

协调多个同时操作的命令：

```markdown
---
description: 运行全面验证
allowed-tools: Bash(*), Read
---

# 全面验证

并行运行验证……

启动：
- 代码质量检查
- 安全扫描
- 依赖审计
- 性能分析

这将需要 2-3 分钟。我将监控所有进程
并在完成后报告。

所有验证完成。摘要：
- 质量：通过（0 个问题）
- 安全：警告（2 个次要问题）
- 依赖：通过
- 性能：通过（达到基线）

详情：
[所有检查的汇总结果]
```

## 工作流状态管理

### 使用 .local.md 文件

在插件专属文件中存储工作流状态：

```markdown
.claude/plugin-name-workflow.local.md:

---
workflow: deployment
stage: testing
started: 2025-01-15T10:30:00Z
environment: staging
branch: feature/new-api
commit: abc123def
tests_passed: false
build_complete: false
---

# 部署工作流状态

当前阶段：测试中
开始时间：2025-01-15 10:30 UTC

已完成步骤：
- 验证
- 分支检查
- 测试（进行中）

待完成步骤：
- 构建
- 部署
- 冒烟测试
```

**在命令中读取状态：**

```markdown
---
description: 继续部署工作流
allowed-tools: Read, Write
---

从 .claude/plugin-name-workflow.local.md 读取工作流状态……

当前阶段：@.claude/plugin-name-workflow.local.md

[解析 YAML frontmatter 以确定下一步]

基于状态的下一操作：[确定的操作]
```

### 工作流恢复

处理中断的工作流：

```markdown
---
description: 恢复部署工作流
allowed-tools: Read
---

# 恢复部署

检查是否有中断的工作流……

状态文件：@.claude/plugin-name-workflow.local.md

**找到工作流：**
- 开始时间：[时间戳]
- 环境：[env]
- 最后完成：[步骤]

**恢复选项：**
1. 从最后一步恢复
2. 从头重新开始
3. 中止并清理

请选择？（1/2/3）
```

## 工作流协调模式

### 跨命令通信

相互发信号的命令：

```markdown
---
description: 标记功能完成
allowed-tools: Write
---

# 标记功能完成

写入完成标记……

创建：.claude/feature-complete.flag

这将通知其他命令功能已准备好进行：
- 集成测试（/integration-test 将自动检测）
- 文档生成（/docs-generate 将包含）
- 发布说明（/release-notes 将添加）

功能已标记为完成。
```

### 工作流锁定

防止并发工作流执行：

```markdown
---
description: 开始部署
allowed-tools: Read, Write, Bash
---

# 开始部署

检查是否有活跃的部署……

如果存在 .claude/deployment.lock：
  错误：部署已在进行中
  开始时间：[锁文件中的时间戳]

  无法启动并发部署。
  等待完成或运行 /deployment-abort

  退出。

创建部署锁……

部署已开始。锁已创建。
[继续部署]
```

## 高级参数处理

### 带默认值的可选参数

```markdown
---
description: 部署（可选版本）
argument-hint: [environment] [version]
---

环境：${1:-staging}
版本：${2:-latest}

将 ${2:-latest} 部署到