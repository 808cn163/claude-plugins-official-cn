# MCP 认证模式

Claude Code 插件中 MCP 服务器的完整认证方式指南。

## 概述

MCP 服务器根据服务器类型和服务需求支持多种认证方式。请选择最适合你的使用场景和安全要求的方式。

## OAuth（自动）

### 工作原理

Claude Code 自动处理 SSE 和 HTTP 服务器的完整 OAuth 2.0 流程：

1. 用户尝试使用 MCP 工具
2. Claude Code 检测到需要认证
3. 打开浏览器进行 OAuth 授权
4. 用户在浏览器中完成授权
5. 令牌由 Claude Code 安全存储
6. 自动刷新令牌

### 配置

```json
{
  "service": {
    "type": "sse",
    "url": "https://mcp.example.com/sse"
  }
}
```

无需额外认证配置！Claude Code 全程自动处理。

### 支持的服务

**已知支持 OAuth 的 MCP 服务器：**
- Asana：`https://mcp.asana.com/sse`
- GitHub（可用时）
- Google 服务（可用时）
- 自定义 OAuth 服务器

### OAuth 权限范围

OAuth 权限范围由 MCP 服务器决定。用户在授权流程中可查看所需权限范围。

**在 README 中记录所需权限范围：**
```markdown
## 认证

本插件需要以下 Asana 权限：
- 读取任务和项目
- 创建和更新任务
- 访问工作区数据
```

### 令牌存储

令牌由 Claude Code 安全存储：
- 插件不可访问
- 静态加密
- 自动刷新
- 注销时清除

### OAuth 故障排查

**认证循环：**
- 清除缓存令牌（退出后重新登录）
- 检查 OAuth 重定向 URL
- 验证服务器 OAuth 配置

**权限范围问题：**
- 用户可能需要为新权限范围重新授权
- 查阅服务器文档了解所需权限范围

**令牌过期：**
- Claude Code 自动刷新
- 刷新失败时提示重新认证

## 基于令牌的认证

### Bearer 令牌

HTTP 和 WebSocket 服务器最常用的认证方式。

**配置：**
```json
{
  "api": {
    "type": "http",
    "url": "https://api.example.com/mcp",
    "headers": {
      "Authorization": "Bearer ${API_TOKEN}"
    }
  }
}
```

**环境变量：**
```bash
export API_TOKEN="your-secret-token-here"
```

### API 密钥

Bearer 令牌的替代方案，通常放在自定义请求头中。

**配置：**
```json
{
  "api": {
    "type": "http",
    "url": "https://api.example.com/mcp",
    "headers": {
      "X-API-Key": "${API_KEY}",
      "X-API-Secret": "${API_SECRET}"
    }
  }
}
```

### 自定义请求头

某些服务使用自定义认证请求头。

**配置：**
```json
{
  "service": {
    "type": "sse",
    "url": "https://mcp.example.com/sse",
    "headers": {
      "X-Auth-Token": "${AUTH_TOKEN}",
      "X-User-ID": "${USER_ID}",
      "X-Tenant-ID": "${TENANT_ID}"
    }
  }
}
```

### 记录令牌要求

在 README 中始终说明：

```markdown
## 配置

### 必需的环境变量

使用插件前请设置以下环境变量：

\`\`\`bash
export API_TOKEN="your-token-here"
export API_SECRET="your-secret-here"
\`\`\`

### 获取令牌

1. 访问 https://api.example.com/tokens
2. 创建新的 API 令牌
3. 复制令牌和密钥
4. 按上述方式设置环境变量

### 令牌权限

API 令牌需要以下权限：
- 资源读取权限
- 创建条目的写入权限
- 删除权限（可选，用于清理操作）
```

## 环境变量认证（stdio）

### 向服务器传递凭据

对于 stdio 服务器，通过环境变量传递凭据：

```json
{
  "database": {
    "command": "python",
    "args": ["-m", "mcp_server_db"],
    "env": {
      "DATABASE_URL": "${DATABASE_URL}",
      "DB_USER": "${DB_USER}",
      "DB_PASSWORD": "${DB_PASSWORD}"
    }
  }
}
```

### 用户环境变量

```bash
# 用户在 shell 中设置这些变量
export DATABASE_URL="postgresql://localhost/mydb"
export DB_USER="myuser"
export DB_PASSWORD="mypassword"
```

### 文档模板

```markdown
## 数据库配置

设置以下环境变量：

\`\`\`bash
export DATABASE_URL="postgresql://host:port/database"
export DB_USER="username"
export DB_PASSWORD="password"
\`\`\`

或创建 `.env` 文件（添加到 `.gitignore`）：

\`\`\`
DATABASE_URL=postgresql://localhost:5432/mydb
DB_USER=myuser
DB_PASSWORD=mypassword
\`\`\`

加载方式：\`source .env\` 或 \`export $(cat .env | xargs)\`
```

## 动态请求头

### 请求头辅助脚本

对于会过期或变化的令牌，使用辅助脚本：

```json
{
  "api": {
    "type": "sse",
    "url": "https://api.example.com",
    "headersHelper": "${CLAUDE_PLUGIN_ROOT}/scripts/get-headers.sh"
  }
}
```

**脚本（get-headers.sh）：**
```bash
#!/bin/bash
# 生成动态认证请求头

# 获取最新令牌
TOKEN=$(get-fresh-token-from-somewhere)

# 输出 JSON 请求头
cat <<EOF
{
  "Authorization": "Bearer $TOKEN",
  "X-Timestamp": "$(date -Iseconds)"
}
EOF
```

### 动态请求头的使用场景

- 需要刷新的短期令牌
- 带 HMAC 签名的令牌
- 基于时间的认证
- 动态租户/工作区选择

## 安全最佳实践

### 应该做的

✅ **使用环境变量：**
```json
{
  "headers": {
    "Authorization": "Bearer ${API_TOKEN}"
  }
}
```

✅ **在 README 中记录所有必需变量**

✅ **始终使用 HTTPS/WSS**

✅ **实现令牌轮换**

✅ **安全存储令牌（用环境变量，不用文件）**

✅ **有 OAuth 时优先使用 OAuth 处理认证**

### 不应该做的

❌ **硬编码令牌：**
```json
{
  "headers": {
    "Authorization": "Bearer sk-abc123..."  // 绝对不行！
  }
}
```

❌ **将令牌提交到 git**

❌ **在文档中分享令牌**

❌ **使用 HTTP 而非 HTTPS**

❌ **将令牌存储在插件文件中**

❌ **记录令牌或敏感请求头**

## 多租户模式

### 工作区/租户选择

**通过环境变量：**
```json
{
  "api": {
    "type": "http",
    "url": "https://api.example.com/mcp",
    "headers": {
      "Authorization": "Bearer ${API_TOKEN}",
      "X-Workspace-ID": "${WORKSPACE_ID}"
    }
  }
}
```

**通过 URL：**
```json
{
  "api": {
    "type": "http",
    "url": "https://${TENANT_ID}.api.example.com/mcp"
  }
}
```

### 每用户配置

用户自行设置工作区：

```bash
export WORKSPACE_ID="my-workspace-123"
export TENANT_ID="my-company"
```

## 认证故障排查

### 常见问题

**401 未授权：**
- 检查令牌是否设置正确
- 确认令牌未过期
- 检查令牌是否有所需权限
- 确保请求头格式正确

**403 禁止访问：**
- 令牌有效但权限不足
- 检查权限范围
- 验证工作区/租户 ID
- 可能需要管理员审批

**找不到令牌：**
```bash
# 检查环境变量是否已设置
echo $API_TOKEN

# 若为空，则设置
export API_TOKEN="your-token"
```

**令牌格式错误：**
```json
// 正确
"Authorization": "Bearer sk-abc123"

// 错误
"Authorization": "sk-abc123"
```

### 调试认证问题

**启用调试模式：**
```bash
claude --debug
```

关注：
- 认证请求头值（已脱敏）
- OAuth 流程进度
- 令牌刷新尝试
- 认证错误

**单独测试认证：**
```bash
# 测试 HTTP 端点
curl -H "Authorization: Bearer $API_TOKEN" \
     https://api.example.com/mcp/health

# 应返回 200 OK
```

## 迁移模式

### 从硬编码迁移到环境变量

**迁移前：**
```json
{
  "headers": {
    "Authorization": "Bearer sk-hardcoded-token"
  }
}
```

**迁移后：**
```json
{
  "headers": {
    "Authorization": "Bearer ${API_TOKEN}"
  }
}
```

**迁移步骤：**
1. 在插件 README 中添加环境变量说明
2. 将配置改为使用 ${VAR}
3. 设置变量后进行测试
4. 删除硬编码值
5. 提交更改

### 从 Basic Auth 迁移到 OAuth

**迁移前：**
```json
{
  "headers": {
    "Authorization": "Basic ${BASE64_CREDENTIALS}"
  }
}
```

**迁移后：**
```json
{
  "type": "sse",
  "url": "https://mcp.example.com/sse"
}
```

**优势：**
- 更高安全性
- 无需管理凭据
- 自动刷新令牌
- 权限范围精细控制

## 高级认证

### 双向 TLS（mTLS）

某些企业服务需要客户端证书。

**MCP 配置中不直接支持。**

**解决方案：** 封装处理 mTLS 的 stdio 服务器：

```json
{
  "secure-api": {
    "command": "${CLAUDE_PLUGIN_ROOT}/servers/mtls-wrapper",
    "args": ["--cert", "${CLIENT_CERT}", "--key", "${CLIENT_KEY}"],
    "env": {
      "API_URL": "https://secure.example.com"
    }
  }
}
```

### JWT 令牌

使用请求头辅助脚本动态生成 JWT 令牌：

```bash
#!/bin/bash
# generate-jwt.sh

# 生成 JWT（使用库或 API 调用）
JWT=$(generate-jwt-token)

echo "{\"Authorization\": \"Bearer $JWT\"}"
```

### HMAC 签名

使用请求头辅助脚本生成 HMAC 签名：

```bash
#!/bin/bash
# generate-hmac.sh

TIMESTAMP=$(date +%s)
SIGNATURE=$(echo -n "${TIMESTAMP}" | openssl dgst -sha256 -hmac "${HMAC_SECRET}" -binary | base64)

echo "{\"X-Timestamp\": \"$TIMESTAMP\", \"X-Signature\": \"$SIGNATURE\"}"
```

## 最佳实践总结

### 插件开发者

1. **优先使用 OAuth**：SSE/HTTP 服务器有 OAuth 时，无需手动管理令牌
2. **用环境变量存储密钥**：永远不要硬编码凭据
3. **记录所有必需变量**：在 README 中列出每个环境变量及获取方式
4. **支持多种认证方式**：如可能，同时支持 OAuth 和令牌认证
5. **安全传输**：始终使用 HTTPS/WSS

### 插件用户

1. **检查 README**：查看插件要求的环境变量
2. **安全存储令牌**：使用密码管理器或密钥链
3. **最小权限原则**：只授予必要的权限
4. **定期轮换令牌**：尤其是高权限令牌
5. **监控使用情况**：定期检查令牌使用日志

## 结论

认证是 MCP 插件安全性的关键。选择合适的认证方式：

- **OAuth**：用户体验最好，Claude Code 全自动处理
- **Bearer 令牌 / API 密钥**：简单直接，通过环境变量配置
- **动态请求头**：适用于短期令牌或需要签名的场景
- **环境变量（stdio）**：适用于本地工具和数据库

无论选择哪种方式，始终遵循安全最佳实践：使用环境变量、启用 HTTPS、记录需求、避免硬编码凭据。