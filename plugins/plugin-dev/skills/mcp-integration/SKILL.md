---
name: mcp-integration
description: 当用户要求「添加 MCP 服务器」、「集成 MCP」、「在插件中配置 MCP」、「使用 .mcp.json」、「设置 Model Context Protocol」、「连接外部服务」，提及「${CLAUDE_PLUGIN_ROOT} 与 MCP」，或讨论 MCP 服务器类型（SSE、stdio、HTTP、WebSocket）时，应使用本技能。提供将 Model Context Protocol 服务器集成到 Claude Code 插件的全面指导，用于外部工具和服务集成。
version: 0.1.0
---

# Claude Code 插件的 MCP 集成

## 概述

Model Context Protocol（MCP）通过提供结构化的工具访问能力，使 Claude Code 插件能够与外部服务和 API 集成。使用 MCP 集成可将外部服务能力以工具形式暴露在 Claude Code 中。

**核心能力：**
- 连接外部服务（数据库、API、文件系统）
- 从单一服务提供 10+ 个相关工具
- 处理 OAuth 和复杂的身份验证流程
- 将 MCP 服务器与插件捆绑以实现自动配置

## MCP 服务器配置方式

插件可通过两种方式捆绑 MCP 服务器：

### 方式一：独立的 .mcp.json（推荐）

在插件根目录创建 `.mcp.json`：

```json
{
  "database-tools": {
    "command": "${CLAUDE_PLUGIN_ROOT}/servers/db-server",
    "args": ["--config", "${CLAUDE_PLUGIN_ROOT}/config.json"],
    "env": {
      "DB_URL": "${DB_URL}"
    }
  }
}
```

**优势：**
- 关注点分离清晰
- 更易于维护
- 适合多服务器场景

### 方式二：内联到 plugin.json

在 plugin.json 中添加 `mcpServers` 字段：

```json
{
  "name": "my-plugin",
  "version": "1.0.0",
  "mcpServers": {
    "plugin-api": {
      "command": "${CLAUDE_PLUGIN_ROOT}/servers/api-server",
      "args": ["--port", "8080"]
    }
  }
}
```

**优势：**
- 单一配置文件
- 适合简单的单服务器插件

## MCP 服务器类型

### stdio（本地进程）

将本地 MCP 服务器作为子进程执行。最适合本地工具和自定义服务器。

**配置：**
```json
{
  "filesystem": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-filesystem", "/allowed/path"],
    "env": {
      "LOG_LEVEL": "debug"
    }
  }
}
```

**适用场景：**
- 文件系统访问
- 本地数据库连接
- 自定义 MCP 服务器
- NPM 打包的 MCP 服务器

**进程管理：**
- Claude Code 负责启动和管理进程
- 通过 stdin/stdout 通信
- Claude Code 退出时进程终止

### SSE（服务器推送事件）

连接到支持 OAuth 的托管 MCP 服务器。最适合云服务。

**配置：**
```json
{
  "asana": {
    "type": "sse",
    "url": "https://mcp.asana.com/sse"
  }
}
```

**适用场景：**
- 官方托管的 MCP 服务器（Asana、GitHub 等）
- 带 MCP 端点的云服务
- 基于 OAuth 的身份验证
- 无需本地安装

**身份验证：**
- OAuth 流程自动处理
- 首次使用时提示用户授权
- Token 由 Claude Code 管理

### HTTP（REST API）

连接到使用 Token 身份验证的 RESTful MCP 服务器。

**配置：**
```json
{
  "api-service": {
    "type": "http",
    "url": "https://api.example.com/mcp",
    "headers": {
      "Authorization": "Bearer ${API_TOKEN}",
      "X-Custom-Header": "value"
    }
  }
}
```

**适用场景：**
- 基于 REST API 的 MCP 服务器
- Token 身份验证
- 自定义 API 后端
- 无状态交互

### WebSocket（实时）

连接到 WebSocket MCP 服务器，实现实时双向通信。

**配置：**
```json
{
  "realtime-service": {
    "type": "ws",
    "url": "wss://mcp.example.com/ws",
    "headers": {
      "Authorization": "Bearer ${TOKEN}"
    }
  }
}
```

**适用场景：**
- 实时数据流
- 持久连接
- 服务器推送通知
- 低延迟要求

## 环境变量展开

所有 MCP 配置均支持环境变量替换：

**${CLAUDE_PLUGIN_ROOT}** — 插件目录（始终使用以确保可移植性）：
```json
{
  "command": "${CLAUDE_PLUGIN_ROOT}/servers/my-server"
}
```

**用户环境变量** — 来自用户 shell：
```json
{
  "env": {
    "API_KEY": "${MY_API_KEY}",
    "DATABASE_URL": "${DB_URL}"
  }
}
```

**最佳实践：** 在插件 README 中记录所有必需的环境变量。

## MCP 工具命名

MCP 服务器提供的工具会自动添加前缀：

**格式：** `mcp__plugin_<插件名>_<服务器名>__<工具名>`

**示例：**
- 插件：`asana`
- 服务器：`asana`
- 工具：`create_task`
- **完整名称：** `mcp__plugin_asana_asana__asana_create_task`

### 在命令中使用 MCP 工具

在命令 frontmatter 中预授权特定 MCP 工具：

```markdown
---
allowed-tools: [
  "mcp__plugin_asana_asana__asana_create_task",
  "mcp__plugin_asana_asana__asana_search_tasks"
]
---
```

**通配符（谨慎使用）：**
```markdown
---
allowed-tools: ["mcp__plugin_asana_asana__*"]
---
```

**最佳实践：** 出于安全考虑，预授权特定工具，而非使用通配符。

## 生命周期管理

**自动启动：**
- MCP 服务器在插件启用时启动
- 在首次工具调用前建立连接
- 配置更改需要重启

**生命周期：**
1. 插件加载
2. 解析 MCP 配置
3. 启动服务器进程（stdio）或建立连接（SSE/HTTP/WS）
4. 发现并注册工具
5. 工具以 `mcp__plugin_...__...` 形式可用

**查看服务器：**
使用 `/mcp` 命令查看所有服务器，包括插件提供的服务器。

## 身份验证模式

### OAuth（SSE/HTTP）

Claude Code 自动处理 OAuth：

```json
{
  "type": "sse",
  "url": "https://mcp.example.com/sse"
}
```

用户首次使用时在浏览器中完成授权，无需额外配置。

### 基于 Token（请求头）

静态或环境变量 Token：

```json
{
  "type": "http",
  "url": "https://api.example.com",
  "headers": {
    "Authorization": "Bearer ${API_TOKEN}"
  }
}
```

在 README 中记录所需的环境变量。

### 环境变量（stdio）

向 MCP 服务器传递配置：

```json
{
  "command": "python",
  "args": ["-m", "my_mcp_server"],
  "env": {
    "DATABASE_URL": "${DB_URL}",
    "API_KEY": "${API_KEY}",
    "LOG_LEVEL": "info"
  }
}
```

## 集成模式

### 模式一：简单工具包装

命令通过 MCP 工具与用户交互：

```markdown
# 命令：create-item.md
---
allowed-tools: ["mcp__plugin_name_server__create_item"]
---

步骤：
1. 从用户处收集条目详情
2. 使用 mcp__plugin_name_server__create_item
3. 确认创建成功
```

**适用场景：** 在 MCP 调用前添加验证或预处理。

### 模式二：自主代理

代理自主使用 MCP 工具：

```markdown
# 代理：data-analyzer.md

分析流程：
1. 通过 mcp__plugin_db_server__query 查询数据
2. 处理并分析结果
3. 生成洞察报告
```

**适用场景：** 无需用户交互的多步骤 MCP 工作流。

### 模式三：多服务器插件

集成多个 MCP 服务器：

```json
{
  "github": {
    "type": "sse",
    "url": "https://mcp.github.com/sse"
  },
  "jira": {
    "type": "sse",
    "url": "https://mcp.jira.com/sse"
  }
}
```

**适用场景：** 跨多个服务的工作流。

## 安全最佳实践

### 使用 HTTPS/WSS

始终使用安全连接：

```json
✅ "url": "https://mcp.example.com/sse"
❌ "url": "http://mcp.example.com/sse"
```

### Token 管理

**应当：**
- ✅ 使用环境变量存储 Token
- ✅ 在 README 中记录所需的环境变量
- ✅ 使用 OAuth 流程处理身份验证

**不应当：**
- ❌ 在配置中硬编码 Token
- ❌ 将 Token 提交到 git
- ❌ 在文档中分享 Token

### 权限范围

仅预授权必要的 MCP 工具：

```markdown
✅ allowed-tools: [
  "mcp__plugin_api_server__read_data",
  "mcp__plugin_api_server__create_item"
]

❌ allowed-tools: ["mcp__plugin_api_server__*"]
```

## 错误处理

### 连接失败

处理 MCP 服务器不可用的情况：
- 在命令中提供降级行为
- 告知用户连接问题
- 检查服务器 URL 和配置

### 工具调用错误

处理 MCP 操作失败：
- 调用 MCP 工具前验证输入
- 提供清晰的错误信息
- 检查频率限制和配额

### 配置错误

验证 MCP 配置：
- 在开发期间测试服务器连通性
- 验证 JSON 语法
- 检查必需的环境变量

## 性能考量

### 懒加载

MCP 服务器按需连接：
- 非所有服务器在启动时连接
- 首次工具调用触发连接
- 连接池自动管理

### 批量处理

尽可能批量处理类似请求：

```
# 推荐：带过滤条件的单次查询
tasks = search_tasks(project="X", assignee="me", limit=50)

# 避免：大量单独查询
for id in task_ids:
    task = get_task(id)
```

## 测试 MCP 集成

### 本地测试

1. 在 `.mcp.json` 中配置 MCP 服务器
2. 在本地安装插件（`.claude-plugin/`）
3. 运行 `/mcp` 验证服务器是否出现
4. 在命令中测试工具调用
5. 使用 `claude --debug` 查看连接日志

### 验证检查清单

- [ ] MCP 配置是有效的 JSON
- [ ] 服务器 URL 正确且可访问
- [ ] 必需的环境变量已记录
- [ ] 工具出现在 `/mcp` 输出中
- [ ] 身份验证正常（OAuth 或 Token）
- [ ] 工具调用从命令中成功执行
- [ ] 错误情况得到优雅处理

## 调试

### 启用调试日志

```bash
claude --debug
```

查找：
- MCP 服务器连接尝试
- 工具发现日志
- 身份验证流程
- 工具调用错误

### 常见问题

**服务器无法连接：**
- 检查 URL 是否正确
- 验证服务器是否正在运行（stdio）
- 检查网络连通性
- 审查身份验证配置

**工具不可用：**
- 验证服务器是否连接成功
- 检查工具名称是否完全匹配
- 运行 `/mcp` 查看可用工具
- 配置更改后重启 Claude Code

**身份验证失败：**
- 清除缓存的认证 Token
- 重新进行身份验证
- 检查 Token 范围和权限
- 验证环境变量是否已设置

## 快速参考

### MCP 服务器类型

| 类型 | 传输方式 | 最适合 | 认证方式 |
|------|-----------|----------|------|
| stdio | 进程 | 本地工具、自定义服务器 | 环境变量 |
| SSE | HTTP | 托管服务、云 API | OAuth |
| HTTP | REST | API 后端、Token 认证 | Token |
| ws | WebSocket | 实时、流式传输 | Token |

### 配置检查清单

- [ ] 已指定服务器类型（stdio/SSE/HTTP/ws）
- [ ] 特定类型的字段已填写完整（command 或 url）
- [ ] 已配置身份验证
- [ ] 已记录环境变量
- [ ] 使用了 HTTPS/WSS（而非 HTTP/WS）
- [ ] 路径使用了 ${CLAUDE_PLUGIN_ROOT}

### 最佳实践

**应当：**
- ✅ 使用 ${CLAUDE_PLUGIN_ROOT} 确保路径可移植
- ✅ 记录必需的环境变量
- ✅ 使用安全连接（HTTPS/WSS）
- ✅ 在命令中预授权特定 MCP 工具
- ✅ 发布前测试 MCP 集成
- ✅ 优雅处理连接和工具错误

**不应当：**
- ❌ 硬编码绝对路径
- ❌ 将凭据提交到 git
- ❌ 使用 HTTP 而非 HTTPS
- ❌ 使用通配符预授权所有工具
- ❌ 跳过错误处理
- ❌ 忘记记录配置步骤

## 附加资源

### 参考文件

详细信息请参阅：

- **`references/server-types.md`** — 每种服务器类型的深度解析
- **`references/authentication.md`** — 身份验证模式和 OAuth
- **`references/tool-usage.md`** — 在命令和代理中使用 MCP 工具

### 配置示例

`examples/` 中的实际示例：

- **`stdio-server.json`** — 本地 stdio MCP 服务器
- **`sse-server.json`** — 带 OAuth 的托管 SSE 服务器
- **`http-server.json`** — 带 Token 认证的 REST API

### 外部资源

- **官方 MCP 文档**：https://modelcontextprotocol.io/
- **Claude Code MCP 文档**：https://docs.claude.com/en/docs/claude-code/mcp
- **MCP SDK**：@modelcontextprotocol/sdk
- **测试**：使用 `claude --debug` 和 `/mcp` 命令

## 实现工作流

向插件添加 MCP 集成的步骤：

1. 选择 MCP 服务器类型（stdio、SSE、HTTP、ws）
2. 在插件根目录创建 `.mcp.json` 并填写配置
3. 所有文件引用使用 ${CLAUDE_PLUGIN_ROOT}
4. 在 README 中记录必需的环境变量
5. 使用 `/mcp` 命令进行本地测试
6. 在相关命令中预授权 MCP 工具
7. 处理身份验证（OAuth 或 Token）
8. 测试错误情况（连接失败、认证错误）
9. 在插件 README 中记录 MCP 集成

自定义/本地服务器优先使用 stdio，带 OAuth 的托管服务优先使用 SSE。
