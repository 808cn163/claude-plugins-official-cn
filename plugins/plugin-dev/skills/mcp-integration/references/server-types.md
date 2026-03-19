# MCP 服务器类型深度解析

Claude Code 插件中所有 MCP 服务器类型的完整参考。

## stdio（标准输入/输出）

### 概述

将本地 MCP 服务器作为子进程执行，通过 stdin/stdout 进行通信。最适合本地工具、自定义服务器和 NPM 包。

### 配置

**基础配置：**
```json
{
  "my-server": {
    "command": "npx",
    "args": ["-y", "my-mcp-server"]
  }
}
```

**含环境变量：**
```json
{
  "my-server": {
    "command": "${CLAUDE_PLUGIN_ROOT}/servers/custom-server",
    "args": ["--config", "${CLAUDE_PLUGIN_ROOT}/config.json"],
    "env": {
      "API_KEY": "${MY_API_KEY}",
      "LOG_LEVEL": "debug",
      "DATABASE_URL": "${DB_URL}"
    }
  }
}
```

### 进程生命周期

1. **启动**：Claude Code 使用 `command` 和 `args` 启动进程
2. **通信**：通过 stdin/stdout 传递 JSON-RPC 消息
3. **生命周期**：进程在整个 Claude Code 会话期间运行
4. **关闭**：Claude Code 退出时终止进程

### 适用场景

**NPM 包：**
```json
{
  "filesystem": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-filesystem", "/path"]
  }
}
```

**自定义脚本：**
```json
{
  "custom": {
    "command": "${CLAUDE_PLUGIN_ROOT}/servers/my-server.js",
    "args": ["--verbose"]
  }
}
```

**Python 服务器：**
```json
{
  "python-server": {
    "command": "python",
    "args": ["-m", "my_mcp_server"],
    "env": {
      "PYTHONUNBUFFERED": "1"
    }
  }
}
```

### 最佳实践

1. **使用绝对路径或 ${CLAUDE_PLUGIN_ROOT}**
2. **为 Python 服务器设置 PYTHONUNBUFFERED**
3. **通过 args 或 env 传递配置，而非 stdin**
4. **优雅处理服务器崩溃**
5. **日志输出到 stderr，不要用 stdout（stdout 用于 MCP 协议）**

### 故障排查

**服务器无法启动：**
- 检查命令是否存在且可执行
- 验证文件路径是否正确
- 检查权限
- 查看 `claude --debug` 日志

**通信失败：**
- 确保服务器正确使用 stdin/stdout
- 检查是否有多余的 print/console.log 语句
- 验证 JSON-RPC 格式

## SSE（服务器推送事件）

### 概述

通过 HTTP 连接到托管 MCP 服务器，使用服务器推送事件进行流式传输。最适合云服务和 OAuth 身份验证。

### 配置

**基础配置：**
```json
{
  "hosted-service": {
    "type": "sse",
    "url": "https://mcp.example.com/sse"
  }
}
```

**含请求头：**
```json
{
  "service": {
    "type": "sse",
    "url": "https://mcp.example.com/sse",
    "headers": {
      "X-API-Version": "v1",
      "X-Client-ID": "${CLIENT_ID}"
    }
  }
}
```

### 连接生命周期

1. **初始化**：建立到 URL 的 HTTP 连接
2. **握手**：MCP 协议协商
3. **流式传输**：服务器通过 SSE 发送事件
4. **请求**：客户端通过 HTTP POST 发起工具调用
5. **重连**：断开后自动重连

### 身份验证

**OAuth（自动）：**
```json
{
  "asana": {
    "type": "sse",
    "url": "https://mcp.asana.com/sse"
  }
}
```

Claude Code 处理 OAuth 流程：
1. 首次使用时提示用户进行身份验证
2. 打开浏览器完成 OAuth 流程
3. 安全存储 Token
4. 自动刷新 Token

**自定义请求头：**
```json
{
  "service": {
    "type": "sse",
    "url": "https://mcp.example.com/sse",
    "headers": {
      "Authorization": "Bearer ${API_TOKEN}"
    }
  }
}
```

### 适用场景

**官方服务：**
- Asana：`https://mcp.asana.com/sse`
- GitHub：`https://mcp.github.com/sse`
- 其他托管 MCP 服务器

**自托管服务器：**
部署自己的 MCP 服务器，并通过 HTTPS + SSE 暴露。

### 最佳实践

1. **始终使用 HTTPS，不要用 HTTP**
2. **尽可能使用 OAuth 处理身份验证**
3. **使用环境变量存储 Token**
4. **优雅处理连接失败**
5. **记录所需的 OAuth 授权范围**

### 故障排查

**连接被拒绝：**
- 检查 URL 是否正确且可访问
- 验证 HTTPS 证书是否有效
- 检查网络连通性
- 检查防火墙设置

**OAuth 失败：**
- 清除缓存的 Token
- 检查 OAuth 授权范围
- 验证重定向 URL
- 重新进行身份验证

## HTTP（REST API）

### 概述

通过标准 HTTP 请求连接到 RESTful MCP 服务器。最适合基于 Token 的身份验证和无状态交互。

### 配置

**基础配置：**
```json
{
  "api": {
    "type": "http",
    "url": "https://api.example.com/mcp"
  }
}
```

**含身份验证：**
```json
{
  "api": {
    "type": "http",
    "url": "https://api.example.com/mcp",
    "headers": {
      "Authorization": "Bearer ${API_TOKEN}",
      "Content-Type": "application/json",
      "X-API-Version": "2024-01-01"
    }
  }
}
```

### 请求/响应流程

1. **工具发现**：GET 请求发现可用工具
2. **工具调用**：POST 请求携带工具名称和参数
3. **响应**：包含结果或错误的 JSON 响应
4. **无状态**：每个请求相互独立

### 身份验证

**Bearer Token：**
```json
{
  "headers": {
    "Authorization": "Bearer ${API_TOKEN}"
  }
}
```

**API Key：**
```json
{
  "headers": {
    "X-API-Key": "${API_KEY}"
  }
}
```

**自定义认证：**
```json
{
  "headers": {
    "X-Auth-Token": "${AUTH_TOKEN}",
    "X-User-ID": "${USER_ID}"
  }
}
```

### 适用场景

- REST API 后端
- 内部服务
- 微服务
- 无服务器函数

### 最佳实践

1. **所有连接使用 HTTPS**
2. **将 Token 存储在环境变量中**
3. **为瞬时故障实现重试逻辑**
4. **处理频率限制**
5. **设置合适的超时时间**

### 故障排查

**HTTP 错误：**
- 401：检查身份验证请求头
- 403：验证权限
- 429：实现频率限制
- 500：检查服务器日志

**超时问题：**
- 必要时增加超时时间
- 检查服务器性能
- 优化工具实现

## WebSocket（实时）

### 概述

通过 WebSocket 连接到 MCP 服务器，实现实时双向通信。最适合流式传输和低延迟应用。

### 配置

**基础配置：**
```json
{
  "realtime": {
    "type": "ws",
    "url": "wss://mcp.example.com/ws"
  }
}
```

**含身份验证：**
```json
{
  "realtime": {
    "type": "ws",
    "url": "wss://mcp.example.com/ws",
    "headers": {
      "Authorization": "Bearer ${TOKEN}",
      "X-Client-ID": "${CLIENT_ID}"
    }
  }
}
```

### 连接生命周期

1. **握手**：WebSocket 升级请求
2. **连接**：持久双向信道
3. **消息**：通过 WebSocket 传输 JSON-RPC
4. **心跳**：保活消息
5. **重连**：断开后自动重连

### 适用场景

- 实时数据流
- 动态更新和通知
- 协同编辑
- 低延迟工具调用
- 服务器推送通知

### 最佳实践

1. **使用 WSS（安全 WebSocket），不要用 WS**
2. **实现心跳/ping-pong**
3. **处理重连逻辑**
4. **断开连接期间缓冲消息**
5. **设置连接超时**

### 故障排查

**连接断开：**
- 实现重连逻辑
- 检查网络稳定性
- 验证服务器是否支持 WebSocket
- 检查防火墙设置

**消息传递：**
- 实现消息确认机制
- 处理乱序消息
- 断开连接期间缓冲消息

## 对比矩阵

| 特性 | stdio | SSE | HTTP | WebSocket |
|---------|-------|-----|------|-----------||
| **传输** | 进程 | HTTP/SSE | HTTP | WebSocket |
| **方向** | 双向 | 服务器→客户端 | 请求/响应 | 双向 |
| **状态** | 有状态 | 有状态 | 无状态 | 有状态 |
| **认证** | 环境变量 | OAuth/请求头 | 请求头 | 请求头 |
| **适合** | 本地工具 | 云服务 | REST API | 实时 |
| **延迟** | 最低 | 中 | 中 | 低 |
| **配置** | 简单 | 中等 | 简单 | 中等 |
| **重连** | 进程重启 | 自动 | 不适用 | 自动 |

## 选择合适的类型

**使用 stdio 当：**
- 运行本地工具或自定义服务器
- 需要最低延迟
- 操作文件系统或本地数据库
- 将服务器与插件一起分发

**使用 SSE 当：**
- 连接到托管服务
- 需要 OAuth 身份验证
- 使用官方 MCP 服务器（Asana、GitHub）
- 需要自动重连

**使用 HTTP 当：**
- 与 REST API 集成
- 需要无状态交互
- 使用基于 Token 的身份验证
- 简单的请求/响应模式

**使用 WebSocket 当：**
- 需要实时更新
- 构建协同功能
- 低延迟至关重要
- 需要双向流式传输

## 类型间迁移

### 从 stdio 迁移到 SSE

**迁移前（stdio）：**
```json
{
  "local-server": {
    "command": "node",
    "args": ["server.js"]
  }
}
```

**迁移后（SSE - 部署服务器）：**
```json
{
  "hosted-server": {
    "type": "sse",
    "url": "https://mcp.example.com/sse"
  }
}
```

### 从 HTTP 迁移到 WebSocket

**迁移前（HTTP）：**
```json
{
  "api": {
    "type": "http",
    "url": "https://api.example.com/mcp"
  }
}
```

**迁移后（WebSocket）：**
```json
{
  "realtime": {
    "type": "ws",
    "url": "wss://api.example.com/ws"
  }
}
```

优势：实时更新、更低延迟、双向通信。

## 高级配置

### 多服务器

组合不同类型：

```json
{
  "local-db": {
    "command": "npx",
    "args": ["-y", "mcp-server-sqlite", "./data.db"]
  },
  "cloud-api": {
    "type": "sse",
    "url": "https://mcp.example.com/sse"
  },
  "internal-service": {
    "type": "http",
    "url": "https://api.example.com/mcp",
    "headers": {
      "Authorization": "Bearer ${API_TOKEN}"
    }
  }
}
```

### 条件配置

使用环境变量切换服务器：

```json
{
  "api": {
    "type": "http",
    "url": "${API_URL}",
    "headers": {
      "Authorization": "Bearer ${API_TOKEN}"
    }
  }
}
```

为开发/生产环境设置不同值：
- 开发：`API_URL=http://localhost:8080/mcp`
- 生产：`API_URL=https://api.production.com/mcp`

## 安全注意事项

### stdio 安全

- 验证命令路径
- 不要运行不受信任的命令
- 限制环境变量暴露
- 最小权限运行服务器进程
- 审计服务器代码

### SSE/HTTP/WebSocket 安全

- 始终使用 HTTPS/WSS
- 用环境变量存储 Token
- 验证 SSL 证书
- 实现请求签名（如需要）
- 监控异常访问模式

### 通用安全原则

- 定期轮换 Token 和密钥
- 记录并审计工具调用
- 实现速率限制
- 验证工具输入和输出
- 保持服务器依赖更新

## 结论

选择正确的 MCP 服务器类型对插件性能和安全至关重要：

- **stdio**：本地工具首选，延迟最低
- **SSE**：云服务和 OAuth 场景的最佳选择
- **HTTP**：REST API 集成的简单方案
- **WebSocket**：实时双向通信的理想选择

根据使用场景、认证需求和性能要求做出选择，并始终遵循安全最佳实践。
