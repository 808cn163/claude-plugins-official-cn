# MCP 服务器推荐

MCP（模型上下文协议）服务器通过连接外部工具和服务来扩展 Claude 的能力。

**注意**：以下为常见 MCP 服务器。请使用网络搜索查找针对代码库具体服务和集成的 MCP 服务器。

## 配置与团队共享

**连接方式：**
1. **项目配置**（`.mcp.json`）- 仅在该目录下可用
2. **全局配置**（`~/.claude.json`）- 跨所有项目可用
3. **提交到仓库的 `.mcp.json`**  - 整个团队均可使用（推荐）

**提示**：将 `.mcp.json` 提交到 git，让整个团队共享相同的 MCP 服务器配置。

**调试**：使用 `claude --mcp-debug` 排查配置问题。

## 文档与知识

### context7
**最适合**：使用热门库/SDK 的项目，希望 Claude 基于最新文档编写代码

| 推荐场景 | 示例 |
|----------|------|
| 使用 React、Vue、Angular | 前端框架 |
| 使用 Express、FastAPI、Django | 后端框架 |
| 使用 Prisma、Drizzle | ORM |
| 使用 Stripe、Twilio、SendGrid | 第三方 API |
| 使用 AWS SDK、Google Cloud | 云 SDK |
| 使用 LangChain、OpenAI SDK | AI/ML 库 |

**价值**：Claude 获取实时文档而非依赖训练数据，减少幻觉 API 和过时模式。

---

## 浏览器与前端

### Playwright MCP
**最适合**：需要浏览器自动化、测试或截图的前端项目

| 推荐场景 | 示例 |
|----------|------|
| React/Vue/Angular 应用 | UI 组件测试 |
| 需要端到端测试 | 用户流程验证 |
| 视觉回归测试 | 截图对比 |
| 调试 UI 问题 | 查看用户所见效果 |
| 表单测试 | 多步骤工作流 |

**价值**：Claude 可与运行中的应用交互、截图、填写表单并验证 UI 行为。

### Puppeteer MCP
**最适合**：无头浏览器自动化、网页抓取

| 推荐场景 | 示例 |
|----------|------|
| 从 HTML 生成 PDF | 报告生成 |
| 网页抓取任务 | 数据提取 |
| 无头测试 | CI 环境 |

---

## 数据库

### Supabase MCP
**最适合**：使用 Supabase 作为后端/数据库的项目

| 推荐场景 | 示例 |
|----------|------|
| 检测到 Supabase 项目 | 依赖中有 `@supabase/supabase-js` |
| 认证 + 数据库需求 | 用户管理应用 |
| 实时功能 | 实时数据同步 |

**价值**：Claude 可直接查询数据表、管理认证并操作 Supabase 存储。

### PostgreSQL MCP
**最适合**：直接访问 PostgreSQL 数据库

| 推荐场景 | 示例 |
|----------|------|
| 原始 PostgreSQL 使用 | 无 ORM 层 |
| 数据库迁移 | Schema 管理 |
| 数据分析任务 | 复杂查询 |
| 调试数据问题 | 查看实际数据 |

### Neon MCP
**最适合**：Neon 无服务器 Postgres 用户

### Turso MCP
**最适合**：Turso/libSQL 边缘数据库用户

---

## 版本控制与 DevOps

### GitHub MCP
**最适合**：需要议题/PR 集成的 GitHub 托管仓库

| 推荐场景 | 示例 |
|----------|------|
| GitHub 仓库 | 含 GitHub remote 的 `.git` |
| 议题驱动开发 | 在提交中引用议题 |
| PR 工作流 | 审查、合并操作 |
| GitHub Actions | CI/CD 流水线访问 |
| 发布管理 | 标签和发布自动化 |

**价值**：Claude 可创建议题、审查 PR、检查工作流运行状态并管理发布。

### GitLab MCP
**最适合**：GitLab 托管仓库

### Linear MCP
**最适合**：使用 Linear 进行议题追踪的团队

| 推荐场景 | 示例 |
|----------|------|
| Linear 工作区 | 类似 `ABC-123` 的议题引用 |
| Sprint 规划 | 待办事项管理 |
| 从代码创建议题 | 自动为 TODO 创建议题 |

---

## 云基础设施

### AWS MCP
**最适合**：AWS 基础设施管理

| 推荐场景 | 示例 |
|----------|------|
| 依赖中有 AWS SDK | `@aws-sdk/*` 包 |
| 基础设施即代码 | Terraform、CDK、SAM |
| Lambda 开发 | 无服务器函数 |
| S3、DynamoDB 使用 | 云数据服务 |

### Cloudflare MCP
**最适合**：Cloudflare Workers、Pages、R2、D1

| 推荐场景 | 示例 |
|----------|------|
| Cloudflare Workers | 边缘函数 |
| Pages 部署 | 静态站点托管 |
| R2 存储 | 对象存储 |
| D1 数据库 | 边缘 SQL 数据库 |

### Vercel MCP
**最适合**：Vercel 部署和配置

---

## 监控与可观测性

### Sentry MCP
**最适合**：错误追踪和调试

| 推荐场景 | 示例 |
|----------|------|
| 已配置 Sentry | 依赖中有 `@sentry/*` |
| 生产环境调试 | 排查错误 |
| 错误模式分析 | 归类相似问题 |
| 发布追踪 | 将部署与错误关联 |

**价值**：Claude 可排查 Sentry 议题、找到根本原因并提出修复建议。

### Datadog MCP
**最适合**：APM、日志和指标

---

## 通信

### Slack MCP
**最适合**：Slack 工作区集成

| 推荐场景 | 示例 |
|----------|------|
| 团队使用 Slack | 发送通知 |
| 部署通知 | 提醒频道 |
| 事故响应 | 发布更新 |

### Notion MCP
**最适合**：用于文档的 Notion 工作区

| 推荐场景 | 示例 |
|----------|------|
| Notion 用于文档 | 读取/更新页面 |
| 知识库 | 搜索文档 |
| 会议记录 | 创建摘要 |

---

## 文件与数据

### Filesystem MCP
**最适合**：超出内置工具能力的高级文件操作

| 推荐场景 | 示例 |
|----------|------|
| 复杂文件操作 | 批量处理 |
| 文件监听 | 监控变更 |
| 高级搜索 | 自定义模式 |

### Memory MCP
**最适合**：跨会话的持久记忆

| 推荐场景 | 示例 |
|----------|------|
| 长期项目 | 记住上下文 |
| 用户偏好 | 存储设置 |
| 学习模式 | 积累知识 |

**价值**：Claude 可跨对话记住项目上下文、决策和模式。

---

## 容器与 DevOps

### Docker MCP
**最适合**：容器管理

| 推荐场景 | 示例 |
|----------|------|
| Docker Compose 文件 | 容器编排 |
| 存在 Dockerfile | 构建镜像 |
| 容器调试 | 查看日志、执行命令 |

### Kubernetes MCP
**最适合**：Kubernetes 集群管理

| 推荐场景 | 示例 |
|----------|------|
| K8s 清单文件 | 部署、扩缩 Pod |
| Helm Chart | 包管理 |
| 集群调试 | Pod 日志、状态 |

---

## AI 与 ML

### Exa MCP
**最适合**：网络搜索和研究

| 推荐场景 | 示例 |
|----------|------|
| 研究任务 | 查找最新信息 |
| 竞品分析 | 市场调研 |
| 文档空白 | 查找示例 |

---

## 快速参考：检测信号

| 检测到 | 建议 MCP 服务器 |
|--------|----------------|
| 热门 npm 包 | context7 |
| React/Vue/Next.js | Playwright MCP |
| `@supabase/supabase-js` | Supabase MCP |
| `pg` 或 `postgres` | PostgreSQL MCP |
| GitHub remote | GitHub MCP |
| `.linear` 或 Linear 引用 | Linear MCP |
| `@aws-sdk/*` | AWS MCP |
| `@sentry/*` | Sentry MCP |
| `docker-compose.yml` | Docker MCP |
| Slack Webhook URL | Slack MCP |
| `@anthropic-ai/sdk` | context7 查 Anthropic 文档 |
