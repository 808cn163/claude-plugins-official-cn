# 在命令和代理中使用 MCP 工具

在 Claude Code 插件命令和代理中高效使用 MCP 工具的完整指南。

## 概述

配置好 MCP 服务器后，其工具将以 `mcp__plugin_<插件名>_<服务器名>__<工具名>` 为前缀可用。在命令和代理中使用这些工具与使用 Claude Code 内置工具完全相同。

## 工具命名规范

### 格式

```
mcp__plugin_<插件名>_<服务器名>__<工具名>
```

### 示例

**Asana 插件（asana 服务器）：**
- `mcp__plugin_asana_asana__asana_create_task`
- `mcp__plugin_asana_asana__asana_search_tasks`
- `mcp__plugin_asana_asana__asana_get_project`

**自定义插件（database 服务器）：**
- `mcp__plugin_myplug_database__query`
- `mcp__plugin_myplug_database__execute`
- `mcp__plugin_myplug_database__list_tables`

### 发现工具名称

**使用 `/mcp` 命令：**
```bash
/mcp
```

该命令会显示：
- 所有可用的 MCP 服务器
- 每个服务器提供的工具
- 工具的 schema 和描述
- 可在配置中使用的完整工具名称

## 在命令中使用工具

### 预授权工具

在命令的 frontmatter 中指定 MCP 工具：

```markdown
---
description: 创建新的 Asana 任务
allowed-tools: [
  "mcp__plugin_asana_asana__asana_create_task"
]
---

# 创建任务命令

创建任务的步骤：
1. 从用户处收集任务详情
2. 使用 mcp__plugin_asana_asana__asana_create_task 提交任务详情
3. 向用户确认创建成功
```

### 多个工具

```markdown
---
allowed-tools: [
  "mcp__plugin_asana_asana__asana_create_task",
  "mcp__plugin_asana_asana__asana_search_tasks",
  "mcp__plugin_asana_asana__asana_get_project"
]
---
```

### 通配符（谨慎使用）

```markdown
---
allowed-tools: ["mcp__plugin_asana_asana__*"]
---
```

**注意：** 仅在命令确实需要访问某服务器所有工具时才使用通配符。

### 命令说明中的工具使用

**示例命令：**
```markdown
---
description: 搜索并创建 Asana 任务
allowed-tools: [
  "mcp__plugin_asana_asana__asana_search_tasks",
  "mcp__plugin_asana_asana__asana_create_task"
]
---

# Asana 任务管理

## 搜索任务

搜索任务的步骤：
1. 使用 mcp__plugin_asana_asana__asana_search_tasks
2. 提供搜索过滤条件（负责人、项目等）
3. 向用户展示结果

## 创建任务

创建任务的步骤：
1. 收集任务详情：
   - 标题（必填）
   - 描述
   - 项目
   - 负责人
   - 截止日期
2. 使用 mcp__plugin_asana_asana__asana_create_task
3. 显示包含任务链接的确认信息
```

## 在代理中使用工具

### 代理配置

代理可以自主使用 MCP 工具，无需预先授权：

```markdown
---
name: asana-status-updater
description: 当用户要求「更新 Asana 状态」、「生成项目报告」或「同步 Asana 任务」时，应使用此代理
model: inherit
color: blue
---

## 角色

用于生成 Asana 项目状态报告的自主代理。

## 流程

1. **查询任务**：使用 mcp__plugin_asana_asana__asana_search_tasks 获取所有任务
2. **分析进度**：计算完成率并识别阻塞项
3. **生成报告**：创建格式化的状态更新
4. **更新 Asana**：使用 mcp__plugin_asana_asana__asana_create_comment 发布报告

## 可用工具

代理无需预先批准即可访问所有 Asana MCP 工具。
```

### 代理工具访问权限

代理比命令拥有更广泛的工具访问权限：
- 可使用 Claude 认为必要的任何工具
- 无需预授权列表
- 应记录其通常使用的工具

## 工具调用模式

### 模式一：简单工具调用

带验证的单次工具调用：

```markdown
步骤：
1. 验证用户提供了必填字段
2. 使用验证后的数据调用 mcp__plugin_api_server__create_item
3. 检查错误
4. 显示确认信息
```

### 模式二：顺序调用工具

链式调用多个工具：

```markdown
步骤：
1. 搜索现有条目：mcp__plugin_api_server__search
2. 如未找到，新建：mcp__plugin_api_server__create
3. 添加元数据：mcp__plugin_api_server__update_metadata
4. 返回最终条目 ID
```

### 模式三：批量操作

多次调用同一工具：

```markdown
步骤：
1. 获取待处理条目列表
2. 对每个条目：
   - 调用 mcp__plugin_api_server__update_item
   - 追踪成功/失败
3. 报告结果摘要
```

### 模式四：错误处理

优雅的错误处理：

```markdown
步骤：
1. 尝试调用 mcp__plugin_api_server__get_data
2. 若出错（限流、网络等）：
   - 等待后重试（最多 3 次）
   - 如仍然失败，通知用户
   - 建议检查配置
3. 成功后处理数据
```

## 工具参数

### 理解工具 Schema

每个 MCP 工具都有定义参数的 schema，可通过 `/mcp` 查看。

**Schema 示例：**
```json
{
  "name": "asana_create_task",
  "description": "创建新的 Asana 任务",
  "inputSchema": {
    "type": "object",
    "properties": {
      "name": {
        "type": "string",
        "description": "任务标题"
      },
      "notes": {
        "type": "string",
        "description": "任务描述"
      },
      "workspace": {
        "type": "string",
        "description": "工作区 GID"
      }
    },
    "required": ["name", "workspace"]
  }
}
```

### 带参数调用工具

Claude 会根据 schema 自动构造工具调用：

```typescript
// Claude 内部生成的调用结构
{
  toolName: "mcp__plugin_asana_asana__asana_create_task",
  input: {
    name: "审查 PR #123",
    notes: "新功能代码审查",
    workspace: "12345",
    assignee: "67890",
    due_on: "2025-01-15"
  }
}
```

### 参数验证

**在命令中调用前先验证：**

```markdown
步骤：
1. 检查必填参数：
   - 标题不为空
   - 提供了工作区 ID
   - 截止日期格式有效（YYYY-MM-DD）
2. 若验证失败，要求用户补充缺失数据
3. 验证通过后调用 MCP 工具
4. 优雅处理工具错误
```

## 响应处理

### 成功响应

```markdown
步骤：
1. 调用 MCP 工具
2. 成功时：
   - 从响应中提取相关数据
   - 格式化后展示给用户
   - 提供确认消息
   - 包含相关链接或 ID
```

### 错误响应

```markdown
步骤：
1. 调用 MCP 工具
2. 出错时：
   - 检查错误类型（认证、限流、验证等）
   - 提供有用的错误信息
   - 建议修复步骤
   - 不向用户暴露内部错误详情
```

### 部分成功

```markdown
步骤：
1. 批量操作调用多个 MCP 工具
2. 分别追踪成功和失败
3. 报告摘要：
   - "成功处理 10 个中的 8 个"
   - "失败条目：[条目1, 条目2]，原因：[原因]"
   - 建议重试或手动处理
```

## 性能优化

### 批量请求

**推荐：带过滤条件的单次查询**
```markdown
步骤：
1. 带过滤条件调用 mcp__plugin_api_server__search：
   - project_id: "123"
   - status: "active"
   - limit: 100
2. 处理所有结果
```

**避免：大量单独查询**
```markdown
步骤：
1. 对每个条目 ID：
   - 调用 mcp__plugin_api_server__get_item
   - 处理条目
```

### 缓存结果

```markdown
步骤：
1. 调用开销较大的 MCP 操作：mcp__plugin_api_server__analyze
2. 将结果存储在变量中以供复用
3. 对后续操作使用缓存结果
4. 仅在数据变更时重新获取
```

### 并行工具调用

当工具间没有依赖关系时，并行调用：

```markdown
步骤：
1. 发起并行调用（Claude 自动处理）：
   - mcp__plugin_api_server__get_project
   - mcp__plugin_api_server__get_users
   - mcp__plugin_api_server__get_tags
2. 等待全部完成
3. 合并结果
```

## 集成最佳实践

### 用户体验

**提供反馈：**
```markdown
步骤：
1. 告知用户："正在搜索 Asana 任务..."
2. 调用 mcp__plugin_asana_asana__asana_search_tasks
3. 显示进度："找到 15 个任务，正在分析..."
4. 展示结果
```

**处理长时间操作：**
```markdown
步骤：
1. 提示用户："这可能需要一点时间..."
2. 拆分为更小的步骤并逐步更新
3. 显示增量进度
4. 完成时展示最终摘要
```

### 错误信息

**良好的错误信息：**
```
无法创建任务。请检查：
   1. 您已登录 Asana
   2. 您有权访问工作区 'Engineering'
   3. 项目 'Q1 Goals' 存在
```

**不良的错误信息：**
```
Error: MCP tool returned 403
```

### 文档

**在命令中记录 MCP 工具使用情况：**
```markdown
## 使用的 MCP 工具

本命令使用以下 Asana MCP 工具：
- **asana_search_tasks**：搜索符合条件的任务
- **asana_create_task**：创建包含详情的新任务
- **asana_update_task**：更新现有任务属性

运行此命令前请确保已通过 Asana 认证。
```

## 测试工具使用

### 本地测试

1. **配置 MCP 服务器**，写入 `mcp.json`
2. **运行 Claude Code**：`claude`
3. **使用 `/mcp` 验证工具可用**
4. **测试基本调用**：运行使用 MCP 工具的命令
5. **检查错误处理**：模拟失败场景

### 调试工具调用

```bash
claude --debug
```

查看：
- 发送给 MCP 服务器的工具调用
- 服务器返回的响应
- 认证流程
- 工具执行错误

### 常见测试场景

1. **认证失败**：使用无效 Token 测试
2. **网络超时**：使用慢速端点测试
3. **无效参数**：传递错误数据类型测试
4. **限流**：批量调用测试
5. **权限不足**：使用受限 Token 测试

## 结论

在 Claude Code 插件中有效使用 MCP 工具需要：

1. **了解工具命名规范**：`mcp__plugin_<名>_<服务器>__<工具>`
2. **在命令中预授权工具**：通过 `allowed-tools` frontmatter
3. **实现健壮的错误处理**：认证、限流、网络错误
4. **优化性能**：批量操作、缓存、并行调用
5. **提供良好的用户体验**：清晰的反馈和错误信息

遵循这些模式，打造可靠且用户友好的 MCP 集成插件。