# 子 Agent 推荐

子 Agent 是并行运行的专项 Claude 实例，每个实例拥有独立的上下文窗口和工具访问权限。它们非常适合专注的审查、分析或生成任务。

**注意**：以下为常见模式。请根据代码库的具体审查和分析需求设计自定义子 Agent。

## 代码审查 Agent

### code-reviewer
**最适合**：对大型代码库进行自动化代码质量检查

| 推荐场景 | 检测方式 |
|----------|----------|
| 大型代码库（>500 个文件） | 文件数量 |
| 频繁代码变更 | 活跃开发状态 |
| 团队希望统一审查标准 | 质量导向 |

**价值**：在你继续工作的同时并行执行代码审查
**模型**：sonnet（质量与速度均衡）
**工具**：Read、Grep、Glob、Bash

---

### security-reviewer
**最适合**：以安全为重点的代码审查

| 推荐场景 | 检测方式 |
|----------|----------|
| 存在认证代码 | `auth/`、`login`、`session` 等模式 |
| 支付处理 | `stripe`、`payment`、`billing` 等模式 |
| 用户数据处理 | `user`、`profile`、`pii` 等模式 |
| 代码中有 API 密钥 | 环境变量模式 |

**价值**：捕获 OWASP 漏洞、认证问题、数据泄露风险
**模型**：sonnet
**工具**：Read、Grep、Glob（只读，确保安全）

---

### test-writer
**最适合**：生成全面的测试覆盖

| 推荐场景 | 检测方式 |
|----------|----------|
| 测试覆盖率低 | 测试文件相对源文件较少 |
| 已有测试套件 | 存在 `tests/`、`__tests__/` |
| 已配置测试框架 | 依赖中有 jest、pytest、vitest |

**价值**：按照项目规范生成测试
**模型**：sonnet
**工具**：Read、Write、Grep、Glob

---

## 专项 Agent

### api-documenter
**最适合**：API 文档生成

| 推荐场景 | 检测方式 |
|----------|----------|
| REST 接口 | Express 路由、FastAPI 路径 |
| GraphQL Schema | `.graphql` 文件 |
| 已有 OpenAPI | `openapi.yaml`、`swagger.json` |
| 未文档化的 API | 无文档的路由 |

**价值**：生成 OpenAPI 规范、接口文档
**模型**：sonnet
**工具**：Read、Write、Grep、Glob

---

### performance-analyzer
**最适合**：发现性能瓶颈

| 推荐场景 | 检测方式 |
|----------|----------|
| 数据库查询 | ORM 使用、原始 SQL |
| 高流量代码 | API 接口、热点路径 |
| 性能投诉 | 用户反映缓慢 |
| 复杂算法 | 嵌套循环、递归 |

**价值**：发现 N+1 查询、O(n²) 算法、内存泄漏
**模型**：sonnet
**工具**：Read、Grep、Glob、Bash

---

### ui-reviewer
**最适合**：前端无障碍访问和用户体验审查

| 推荐场景 | 检测方式 |
|----------|----------|
| React/Vue/Angular | 检测到前端框架 |
| 组件库 | 存在 `components/` 目录 |
| 面向用户的 UI | 不仅仅是 API 项目 |

**价值**：发现无障碍访问问题、用户体验问题、响应式设计缺陷
**模型**：sonnet
**工具**：Read、Grep、Glob

---

## 实用 Agent

### dependency-updater
**最适合**：安全地更新依赖

| 推荐场景 | 检测方式 |
|----------|----------|
| 依赖过时 | `npm outdated` 有结果 |
| 安全公告 | `npm audit` 有警告 |
| 落后主版本 | 版本差距较大 |

**价值**：逐步更新依赖并同步测试
**模型**：sonnet
**工具**：Read、Write、Bash、Grep

---

### migration-helper
**最适合**：框架/版本迁移

| 推荐场景 | 检测方式 |
|----------|----------|
| 需要重大升级 | 框架版本非常旧 |
| 即将有破坏性变更 | 弃用警告 |
| 计划重构 | 架构变更 |

**价值**：逐步规划并执行迁移
**模型**：opus（需要复杂推理）
**工具**：Read、Write、Grep、Glob、Bash

---

## 快速参考：检测信号 → 推荐子 Agent

| 检测到 | 推荐子 Agent |
|--------|--------------|
| 大型代码库 | code-reviewer |
| 认证/支付代码 | security-reviewer |
| 测试较少 | test-writer |
| API 路由 | api-documenter |
| 数据库密集型 | performance-analyzer |
| 前端组件 | ui-reviewer |
| 依赖过时 | dependency-updater |
| 框架版本老旧 | migration-helper |

---

## 子 Agent 放置位置

子 Agent 配置在 `.claude/agents/` 中：

```
.claude/
└── agents/
    ├── code-reviewer.md
    ├── security-reviewer.md
    └── test-writer.md
```

---

## 模型选择指南

| 模型 | 最适合 | 权衡 |
|------|--------|------|
| **haiku** | 简单、重复的检查 | 快速、低成本，但不够深入 |
| **sonnet** | 大多数审查/分析任务 | 均衡（推荐默认） |
| **opus** | 复杂迁移、架构设计 | 深入、较慢、成本较高 |

---

## 工具访问指南

| 访问级别 | 工具 | 使用场景 |
|----------|------|----------|
| 只读 | Read、Grep、Glob | 审查、分析 |
| 可写 | + Write | 代码生成、文档 |
| 完整 | + Bash | 迁移、测试 |
