---
name: claude-automation-recommender
description: 分析代码库并推荐 Claude Code 自动化方案（钩子、子 Agent、技能、插件、MCP 服务器）。当用户询问自动化建议、想优化 Claude Code 配置、提到改善 Claude Code 工作流、询问如何为项目初次配置 Claude Code，或想了解应使用哪些 Claude Code 功能时，调用此技能。
tools: Read, Glob, Grep, Bash
---

# Claude 自动化推荐器

分析代码库模式，为所有可扩展选项推荐量身定制的 Claude Code 自动化方案。

**此技能只读。** 它分析代码库并输出建议，不创建或修改任何文件。用户自行实施建议，或单独请求 Claude 协助构建。

## 输出规范

- **每类推荐 1-2 个**：避免信息过载，每个类别仅推荐价值最高的 1-2 个自动化方案
- **若用户指定类型**：仅关注该类型，提供更多选项（3-5 个建议）
- **超越参考列表**：参考文件包含常见模式，但应通过网络搜索查找针对代码库工具、框架和库的特定建议
- **告知用户可索取更多**：最后说明用户可针对任意具体类别请求更多建议

## 自动化类型概览

| 类型 | 最适合 |
|------|--------|
| **钩子** | 工具事件触发的自动操作（保存时格式化、检查代码、屏蔽编辑） |
| **子 Agent** | 并行运行的专项审查器/分析器 |
| **技能** | 打包的专业知识、工作流和可重复任务（由 Claude 或用户通过 `/技能名` 调用） |
| **插件** | 可安装的技能集合 |
| **MCP 服务器** | 外部工具集成（数据库、API、浏览器、文档） |

## 工作流

### 阶段一：代码库分析

收集项目上下文：

```bash
# 检测项目类型和工具
ls -la package.json pyproject.toml Cargo.toml go.mod pom.xml 2>/dev/null
cat package.json 2>/dev/null | head -50

# 检查依赖项以推荐 MCP 服务器
cat package.json 2>/dev/null | grep -E '"(react|vue|angular|next|express|fastapi|django|prisma|supabase|stripe)"'

# 检查现有 Claude Code 配置
ls -la .claude/ CLAUDE.md 2>/dev/null

# 分析项目结构
ls -la src/ app/ lib/ tests/ components/ pages/ api/ 2>/dev/null
```

**需要捕捉的关键指标：**

| 类别 | 查找内容 | 用于推荐 |
|------|----------|----------|
| 语言/框架 | package.json、pyproject.toml、导入模式 | 钩子、MCP 服务器 |
| 前端技术栈 | React、Vue、Angular、Next.js | Playwright MCP、前端技能 |
| 后端技术栈 | Express、FastAPI、Django | API 文档工具 |
| 数据库 | Prisma、Supabase、原始 SQL | 数据库 MCP 服务器 |
| 外部 API | Stripe、OpenAI、AWS SDK | context7 MCP 查文档 |
| 测试 | Jest、pytest、Playwright 配置 | 测试钩子、子 Agent |
| CI/CD | GitHub Actions、CircleCI | GitHub MCP 服务器 |
| 问题追踪 | Linear、Jira 引用 | 问题追踪 MCP |
| 文档模式 | OpenAPI、JSDoc、文档字符串 | 文档技能 |

### 阶段二：生成建议

基于分析结果，跨所有类别生成建议：

#### A. MCP 服务器建议

详细模式请参见 [references/mcp-servers.md](references/mcp-servers.md)。

| 代码库信号 | 推荐 MCP 服务器 |
|------------|----------------|
| 使用热门库（React、Express 等） | **context7** - 实时文档查询 |
| 有 UI 测试需求的前端项目 | **Playwright** - 浏览器自动化/测试 |
| 使用 Supabase | **Supabase MCP** - 直接数据库操作 |
| PostgreSQL/MySQL 数据库 | **数据库 MCP** - 查询和 Schema 工具 |
| GitHub 仓库 | **GitHub MCP** - 议题、PR、Actions |
| 使用 Linear 管理议题 | **Linear MCP** - 议题管理 |
| AWS 基础设施 | **AWS MCP** - 云资源管理 |
| Slack 工作区 | **Slack MCP** - 团队通知 |
| 需要跨会话记忆 | **Memory MCP** - 跨会话记忆 |
| Sentry 错误追踪 | **Sentry MCP** - 错误排查 |
| Docker 容器 | **Docker MCP** - 容器管理 |

#### B. 技能建议

详情请参见 [references/skills-reference.md](references/skills-reference.md)。

在 `.claude/skills/<name>/SKILL.md` 创建技能。部分技能也可通过插件获取：

| 代码库信号 | 技能 | 插件 |
|------------|------|------|
| 构建插件 | skill-development | plugin-dev |
| Git 提交 | commit | commit-commands |
| React/Vue/Angular | frontend-design | frontend-design |
| 自动化规则 | writing-rules | hookify |
| 功能规划 | feature-dev | feature-dev |

**需要创建的自定义技能**（含模板、脚本、示例）：

| 代码库信号 | 需创建的技能 | 调用方式 |
|------------|-------------|----------|
| API 路由 | **api-doc**（含 OpenAPI 模板） | 均可 |
| 数据库项目 | **create-migration**（含验证脚本） | 仅用户 |
| 测试套件 | **gen-test**（含示例测试） | 仅用户 |
| 组件库 | **new-component**（含模板） | 仅用户 |
| PR 工作流 | **pr-check**（含检查清单） | 仅用户 |
| 发布流程 | **release-notes**（含 git 上下文） | 仅用户 |
| 代码风格 | **project-conventions** | 仅 Claude |
| 入职引导 | **setup-dev**（含前置检查脚本） | 仅用户 |

#### C. 钩子建议

配置详情请参见 [references/hooks-patterns.md](references/hooks-patterns.md)。

| 代码库信号 | 推荐钩子 |
|------------|----------|
| 已配置 Prettier | PostToolUse：编辑时自动格式化 |
| 已配置 ESLint/Ruff | PostToolUse：编辑时自动检查 |
| TypeScript 项目 | PostToolUse：编辑时类型检查 |
| 存在测试目录 | PostToolUse：运行相关测试 |
| 存在 `.env` 文件 | PreToolUse：屏蔽 `.env` 编辑 |
| 存在锁文件 | PreToolUse：屏蔽锁文件编辑 |
| 安全敏感代码 | PreToolUse：需要确认 |

#### D. 子 Agent 建议

模板请参见 [references/subagent-templates.md](references/subagent-templates.md)。

| 代码库信号 | 推荐子 Agent |
|------------|--------------|
| 大型代码库（>500 个文件） | **code-reviewer** - 并行代码审查 |
| 含认证/支付代码 | **security-reviewer** - 安全审计 |
| API 项目 | **api-documenter** - OpenAPI 生成 |
| 性能敏感 | **performance-analyzer** - 瓶颈检测 |
| 前端为主 | **ui-reviewer** - 无障碍访问审查 |
| 需要补充测试 | **test-writer** - 测试生成 |

#### E. 插件建议

可用插件请参见 [references/plugins-reference.md](references/plugins-reference.md)。

| 代码库信号 | 推荐插件 |
|------------|----------|
| 通用生产力 | **anthropic-agent-skills** - 核心技能包 |
| 文档工作流 | 安装 docx、xlsx、pdf 技能 |
| 前端开发 | **frontend-design** 插件 |
| 构建 AI 工具 | **mcp-builder** 用于 MCP 开发 |

### 阶段三：输出建议报告

清晰格式化建议。**每类仅包含 1-2 个建议** - 针对该代码库最有价值的方案。跳过不相关的类别。

````markdown
## Claude Code 自动化建议

我已分析你的代码库，为每个类别确定了最优自动化方案。以下是每类前 1-2 个建议：

### 代码库概况
- **类型**：[检测到的语言/运行时]
- **框架**：[检测到的框架]
- **主要库**：[检测到的相关库]

---

### 🔌 MCP 服务器

#### context7
**原因**：[基于检测到的库的具体理由]
**安装**：`claude mcp add context7`

---

### 🎯 技能

#### [技能名称]
**原因**：[具体理由]
**创建位置**：`.claude/skills/[name]/SKILL.md`
**调用方式**：仅用户 / 均可 / 仅 Claude
**也可通过插件获取**：[plugin-name]（如适用）
```yaml
---
name: [skill-name]
description: [功能描述]
disable-model-invocation: true  # 仅用户调用时
---
```

---

### ⚡ 钩子

#### [钩子名称]
**原因**：[基于检测到的配置的具体理由]
**位置**：`.claude/settings.json`

---

### 🤖 子 Agent

#### [Agent 名称]
**原因**：[基于代码库模式的具体理由]
**位置**：`.claude/agents/[name].md`

---

**想要更多？** 可针对任意具体类别请求更多建议（例如："给我更多 MCP 服务器选项" 或 "还有哪些钩子会有帮助？"）。

**想要帮助实施？** 直接告诉我，我可以帮你配置上述任意建议。
````

## 决策框架

### 何时推荐 MCP 服务器
- 需要外部服务集成（数据库、API）
- 需要为库/SDK 查询文档
- 需要浏览器自动化或测试
- 需要团队工具集成（GitHub、Linear、Slack）
- 需要云基础设施管理

### 何时推荐技能

- 文档生成（docx、xlsx、pptx、pdf — 也可通过插件获取）
- 频繁重复的提示或工作流
- 带参数的项目特定任务
- 将模板或脚本应用于任务（技能可捆绑支持文件）
- 通过 `/技能名` 调用的快捷操作
- 需要隔离运行的工作流（`context: fork`）

**调用控制：**
- `disable-model-invocation: true` — 仅用户调用（用于有副作用的操作：部署、提交、发送）
- `user-invocable: false` — 仅 Claude 调用（用于背景知识）
- 默认（两者都不设置）— 均可调用

### 何时推荐钩子
- 重复性的编辑后操作（格式化、检查）
- 保护规则（屏蔽敏感文件编辑）
- 验证检查（测试、类型检查）

### 何时推荐子 Agent
- 需要专项专业知识（安全、性能）
- 并行审查工作流
- 后台质量检查

### 何时推荐插件
- 需要多个相关技能
- 需要预打包的自动化包
- 团队统一规范

---

## 配置提示

### MCP 服务器配置

**团队共享**：将 `.mcp.json` 提交到仓库，让整个团队使用相同的 MCP 服务器

**调试**：使用 `--mcp-debug` 标志识别配置问题

**推荐的前置条件：**
- GitHub CLI（`gh`）- 启用原生 GitHub 操作
- Puppeteer/Playwright CLI - 用于浏览器 MCP 服务器

### 无头模式（用于 CI/自动化）

推荐在自动化流水线中使用无头 Claude：

```bash
# 预提交钩子示例
claude -p "修复 src/ 中的 lint 错误" --allowedTools Edit,Write

# 带结构化输出的 CI 流水线
claude -p "<提示>" --output-format stream-json | your_command
```

### 钩子的权限配置

在 `.claude/settings.json` 中配置允许的工具：

```json
{
  "permissions": {
    "allow": ["Edit", "Write", "Bash(npm test:*)", "Bash(git commit:*)"]
  }
}
```
