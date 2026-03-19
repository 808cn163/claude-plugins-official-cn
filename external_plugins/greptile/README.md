# Greptile

[Greptile](https://greptile.com) 是一款面向 GitHub 和 GitLab 的 AI 代码审查 Agent，可自动审查拉取请求。本插件将 Claude Code 与您的 Greptile 账号连接，让您可以直接在终端中查看并解决 Greptile 的审查意见。

## 配置

### 1. 创建 Greptile 账号

访问 [greptile.com](https://greptile.com) 注册账号并关联您的 GitHub 或 GitLab 仓库。

### 2. 获取 API 密钥

1. 前往 [API 设置页面](https://app.greptile.com/settings/api)
2. 生成新的 API 密钥
3. 复制密钥

### 3. 设置环境变量

在 Shell 配置文件（`.bashrc`、`.zshrc` 等）中添加：

```bash
export GREPTILE_API_KEY="your-api-key-here"
```

然后重新加载 Shell 或运行 `source ~/.zshrc`。

## 可用工具

### 拉取请求工具
- `list_pull_requests` - 列出 PR，可按仓库、分支、作者或状态进行过滤
- `get_merge_request` - 获取 PR 详细信息，包括审查分析
- `list_merge_request_comments` - 获取 PR 上的所有评论，支持过滤选项

### 代码审查工具
- `list_code_reviews` - 列出代码审查，支持可选过滤
- `get_code_review` - 获取代码审查详细信息
- `trigger_code_review` - 对 PR 发起新的 Greptile 审查

### 评论搜索
- `search_greptile_comments` - 在所有 Greptile 审查评论中搜索

### 自定义上下文工具
- `list_custom_context` - 列出您组织的编码规范和规则
- `get_custom_context` - 获取特定规范的详细信息
- `search_custom_context` - 按内容搜索规范
- `create_custom_context` - 创建新的编码规范

## 使用示例

您可以向 Claude Code 提问：
- "显示 Greptile 对当前 PR 的评论，并帮我解决这些问题"
- "Greptile 在 PR #123 上发现了哪些问题？"
- "对当前分支触发一次 Greptile 审查"

## 文档

更多信息请访问 [greptile.com/docs](https://greptile.com/docs)。
