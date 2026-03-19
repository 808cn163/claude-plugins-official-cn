# 交互式命令模式

通过 AskUserQuestion 工具收集用户反馈并做出决策的命令创建完整指南。

## 概述

某些命令需要用户输入，但简单的参数并不适用。例如：
- 在多个复杂选项之间进行权衡选择
- 从列表中选择多个项目
- 需要解释才能做出的决策
- 交互式地收集偏好或配置

对于这些情况，在命令执行中使用 **AskUserQuestion 工具**，而非依赖命令参数。

## 何时使用 AskUserQuestion

### 应使用 AskUserQuestion 的场景：

1. **需要解释的多选决策**
2. **需要上下文才能选择的复杂选项**
3. **多选场景**（选择多个项目）
4. **配置偏好收集**
5. **根据答案自适应的交互式工作流**

### 应使用命令参数的场景：

1. **简单值**（文件路径、数字、名称）
2. **用户已有的已知输入**
3. **应该可以自动化的可脚本化工作流**
4. **快速调用**（弹窗问答会拖慢速度）

## AskUserQuestion 基础

### 工具参数

```typescript
{
  questions: [
    {
      question: "我们应该使用哪种认证方式？",
      header: "认证方式",  // 简短标签（最多 12 个字符）
      multiSelect: false,  // true 表示允许多选
      options: [
        {
          label: "OAuth 2.0",
          description: "行业标准，支持多个提供商"
        },
        {
          label: "JWT",
          description: "无状态，适合 API"
        },
        {
          label: "Session",
          description: "传统方式，服务器端状态"
        }
      ]
    }
  ]
}
```

**关键说明：**
- 用户始终可以选择「其他」以提供自定义输入（自动提供）
- `multiSelect: true` 允许选择多个选项
- 选项应为 2–4 个（不要过多）
- 每次工具调用可提问 1–4 个问题

## 用户交互的命令模式

### 基础交互式命令

```markdown
---
description: 交互式设置命令
allowed-tools: AskUserQuestion, Write
---

# 交互式插件设置

此命令将通过一系列问题引导你完成插件配置。

## 步骤一：收集配置

使用 AskUserQuestion 工具提问：

**问题 1 - 部署目标：**
- header: 「部署到」
- question: 「你将使用哪个部署平台？」
- options:
  - AWS（Amazon Web Services，含 ECS/EKS）
  - GCP（Google Cloud，含 GKE）
  - Azure（Microsoft Azure，含 AKS）
  - Local（本地机器上的 Docker）

**问题 2 - 环境策略：**
- header: 「环境」
- question: 「你需要几个环境？」
- options:
  - 单一（仅生产环境）
  - 标准（开发、预发布、生产）
  - 完整（开发、QA、预发布、生产）

**问题 3 - 要启用的功能：**
- header: 「功能」
- question: 「你想启用哪些功能？」
- multiSelect: true
- options:
  - 自动扩缩容（自动资源扩缩）
  - 监控（健康检查和指标）
  - CI/CD（自动化部署流水线）
  - 备份（自动数据库备份）

## 步骤二：处理答案

根据 AskUserQuestion 收到的答案：

1. 解析部署目标选择
2. 设置特定环境的配置
3. 启用所选功能
4. 生成配置文件

## 步骤三：生成配置

创建 `.claude/plugin-name.local.md`，包含：

\`\`\`yaml
---
deployment_target: [问题1的答案]
environments: [问题2的答案]
features:
  auto_scaling: [若在问题3中选择则为 true]
  monitoring: [若在问题3中选择则为 true]
  ci_cd: [若在问题3中选择则为 true]
  backups: [若在问题3中选择则为 true]
---

# 插件配置

生成时间：[时间戳]
目标：[deployment_target]
环境：[environments]
\`\`\`

## 步骤四：确认和后续步骤

确认配置已创建，并引导用户完成后续步骤。
```

### 多阶段交互式工作流

```markdown
---
description: 多阶段交互式工作流
allowed-tools: AskUserQuestion, Read, Write, Bash
---

# 多阶段部署设置

此命令分阶段引导完成部署设置，根据答案自适应调整。

## 阶段一：基础配置

使用 AskUserQuestion 询问部署基础设置。

根据答案确定需要进一步提问的内容。

## 阶段二：高级选项（条件）

如果用户在阶段一选择了「高级」部署：

使用 AskUserQuestion 询问：
- 负载均衡策略
- 缓存配置
- 安全加固选项

如果用户选择了「简单」部署：
- 跳过高级问题
- 使用合理的默认值

## 阶段三：确认

显示所有选择的摘要。

使用 AskUserQuestion 进行最终确认：
- header: 「确认」
- question: 「此配置是否正确？」
- options:
  - 是（继续设置）
  - 否（重新开始）
  - 修改（让我调整特定设置）

如果选择「修改」，询问要更改哪项设置。

## 阶段四：执行设置

根据已确认的配置执行设置步骤。
```

## 交互式问题设计

### 问题结构

**好的问题：**
```markdown
问题：「我们应该为此项目使用哪个数据库？」
Header: 「数据库」
选项：
  - PostgreSQL（关系型，ACID 兼容，最适合复杂查询）
  - MongoDB（文档存储，灵活 Schema，最适合快速迭代）
  - Redis（内存型，快速，最适合缓存和会话）
```

**不好的问题：**
```markdown
问题：「数据库？」  // 过于模糊
Header: 「DB」  // 缩写不清晰
选项：
  - 选项 1  // 描述不清
  - 选项 2
```

### 选项设计最佳实践

**清晰的标签：**
- 使用 1–5 个词
- 具体且描述性强
- 不使用无上下文的术语

**有用的描述：**
- 解释选项的含义
- 提及主要优势或权衡
- 帮助用户做出明智决策
- 保持 1–2 句话

**适当的数量：**
- 每个问题 2–4 个选项
- 不要用太多选项造成困扰
- 对相关选项进行分组
- 「其他」自动提供

### 多选问题

**何时使用 multiSelect：**

```markdown
使用 AskUserQuestion 启用功能：

问题：「你想启用哪些功能？」
Header: 「功能」
multiSelect: true  // 允许多选
选项：
  - 日志（详细操作日志）
  - 指标（性能监控）
  - 告警（错误通知）
  - 备份（自动备份）
```

用户可以选择任意组合：全不选、部分选或全选。

**何时不使用 multiSelect：**

```markdown
问题：「使用哪种认证方式？」
multiSelect: false  // 只能选择一种认证方式
```

互斥的选项不应使用 multiSelect。

## 含 AskUserQuestion 的命令模式

### 模式一：简单是/否决策

```markdown
---
description: 带确认的命令
allowed-tools: AskUserQuestion, Bash
---

# 破坏性操作

此操作将删除所有缓存数据。

使用 AskUserQuestion 进行确认：

问题：「此操作将删除所有缓存数据，确定继续吗？」
Header: 「确认」
选项：
  - 是（继续删除）
  - 否（取消操作）

如果用户选择「是」：
  执行删除
  报告完成情况

如果用户选择「否」：
  取消操作
  不做任何更改退出
```

### 模式二：多个配置问题

```markdown
---
description: 多问题配置
allowed-tools: AskUserQuestion, Write
---

# 项目配置设置

通过多个问题收集配置。

在一次调用中使用 AskUserQuestion 提出多个问题：

**问题 1：**
- question: 「使用哪种编程语言？」
- header: 「语言」
- options: Python、TypeScript、Go、Rust

**问题 2：**
- question: 「使用哪个测试框架？」
- header: 「测试」
- options: Jest、PyTest、Go Test、Cargo Test
  （根据问题 1 的语言进行适配）

**问题 3：**
- question: 「使用哪个 CI/CD 平台？」
- header: 「CI/CD」
- options: GitHub Actions、GitLab CI、CircleCI

**问题 4：**
- question: 「需要哪些功能？」
- header: 「功能」
- multiSelect: true
- options: Lint、类型检查、代码覆盖率、安全扫描

综合处理所有答案，生成统一的配置。
```

### 模式三：条件问题流

```markdown
---
description: 条件式交互工作流
allowed-tools: AskUserQuestion, Read, Write
---

# 自适应配置

## 问题 1：部署复杂度

使用 AskUserQuestion：

问题：「你的部署有多复杂？」
Header: 「复杂度」
选项：
  - 简单（单台服务器，部署直接）
  - 标准（多台服务器，负载均衡）
  - 复杂（微服务，容器编排）

##