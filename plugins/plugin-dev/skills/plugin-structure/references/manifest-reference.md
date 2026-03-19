# 插件清单参考

`plugin.json` 配置的完整参考文档。

## 文件位置

**必需路径**：`.claude-plugin/plugin.json`

清单必须位于插件根目录的 `.claude-plugin/` 目录中。没有此文件或位置不正确，Claude Code 将无法识别该插件。

## 完整字段参考

### 核心字段

#### name（必填）

**类型**：字符串
**格式**：kebab-case
**示例**：`"test-automation-suite"`

插件的唯一标识符，用于：
- 在 Claude Code 中标识插件
- 与其他插件的冲突检测
- 命令命名空间（可选）

**要求**：
- 在所有已安装插件中必须唯一
- 仅使用小写字母、数字和连字符
- 不含空格或特殊字符
- 以字母开头
- 以字母或数字结尾

**验证规则**：
```javascript
/^[a-z][a-z0-9]*(-[a-z0-9]+)*$/
```

**示例**：
- ✅ 正确：`api-tester`、`code-review`、`git-workflow-automation`
- ❌ 错误：`API Tester`、`code_review`、`-git-workflow`、`test-`

#### version

**类型**：字符串
**格式**：语义化版本（MAJOR.MINOR.PATCH）
**示例**：`"2.1.0"`
**默认值**：未指定时为 `"0.1.0"`

语义化版本规范：
- **MAJOR**：不兼容的 API 变更、破坏性变更
- **MINOR**：向后兼容的新功能
- **PATCH**：向后兼容的 bug 修复

**预发布版本**：
- `"1.0.0-alpha.1"` - Alpha 版本
- `"1.0.0-beta.2"` - Beta 版本
- `"1.0.0-rc.1"` - 候选发布版本

**示例**：
- `"0.1.0"` - 初始开发版本
- `"1.0.0"` - 第一个稳定版本
- `"1.2.3"` - 1.2 的补丁更新
- `"2.0.0"` - 含破坏性变更的主版本

#### description

**类型**：字符串
**建议长度**：50-200 字符
**示例**：`"自动化代码审查工作流，含风格检查和自动反馈"`

对插件用途和功能的简要说明。

**最佳实践**：
- 聚焦于插件的功能，而非实现方式
- 使用主动语态
- 提及核心功能或价值
- 保持在 200 字符以内以适配市场展示

**示例**：
- ✅ "通过代码分析和覆盖率报告生成全面的测试套件"
- ✅ "与 Jira 集成，实现自动问题跟踪和迭代管理"
- ❌ "一个帮你做测试的插件"
- ❌ "这是一个非常长的描述，详细介绍了每一个功能特性..."

### 元数据字段

#### author

**类型**：对象
**字段**：name（必填）、email（可选）、url（可选）

```json
{
  "author": {
    "name": "张开发",
    "email": "zhang@example.com",
    "url": "https://zhangdev.com"
  }
}
```

**字符串简写格式**：
```json
{
  "author": "张开发 <zhang@example.com> (https://zhangdev.com)"
}
```

**用途**：
- 署名与归因
- 支持或问题联系方式
- 市场展示
- 社区认可

#### homepage

**类型**：字符串（URL）
**示例**：`"https://docs.example.com/plugins/my-plugin"`

插件文档或主页的链接。

**应指向**：
- 插件文档站点
- 项目主页
- 详细使用指南
- 安装说明

**不适合**：
- 源代码（使用 `repository` 字段）
- 问题追踪器（在文档中包含）
- 个人网站（使用 `author.url`）

#### repository

**类型**：字符串（URL）或对象
**示例**：`"https://github.com/user/plugin-name"`

源代码仓库位置。

**字符串格式**：
```json
{
  "repository": "https://github.com/user/plugin-name"
}
```

**对象格式**（详细）：
```json
{
  "repository": {
    "type": "git",
    "url": "https://github.com/user/plugin-name.git",
    "directory": "packages/plugin-name"
  }
}
```

**用途**：
- 源代码访问
- 问题反馈
- 社区贡献
- 透明度与信任

#### license

**类型**：字符串
**格式**：SPDX 标识符
**示例**：`"MIT"`

软件许可证标识符。

**常见许可证**：
- `"MIT"` - 宽松许可，常见选择
- `"Apache-2.0"` - 含专利授权的宽松许可
- `"GPL-3.0"` - Copyleft
- `"BSD-3-Clause"` - 宽松许可
- `"ISC"` - 宽松许可，类似 MIT
- `"UNLICENSED"` - 专有，非开源

**完整列表**：https://spdx.org/licenses/

**多许可证**：
```json
{
  "license": "(MIT OR Apache-2.0)"
}
```

#### keywords

**类型**：字符串数组
**示例**：`["testing", "automation", "ci-cd", "quality-assurance"]`

用于插件发现和分类的标签。

**最佳实践**：
- 使用 5-10 个关键词
- 包含功能类别
- 添加技术名称
- 使用常见搜索词
- 避免重复插件名称

**建议分类**：
- 功能：`testing`、`debugging`、`documentation`、`deployment`
- 技术：`typescript`、`python`、`docker`、`aws`
- 工作流：`ci-cd`、`code-review`、`git-workflow`
- 领域：`web-development`、`data-science`、`devops`

### 组件路径字段

#### commands

**类型**：字符串或字符串数组
**默认值**：`["./commands"]`
**示例**：`"./cli-commands"`

包含命令定义的额外目录或文件。

**单个路径**：
```json
{
  "commands": "./custom-commands"
}
```

**多个路径**：
```json
{
  "commands": [
    "./commands",
    "./admin-commands",
    "./experimental-commands"
  ]
}
```

**行为**：补充默认的 `commands/` 目录（不替换）

**使用场景**：
- 按类别组织命令
- 将稳定命令与实验性命令分离
- 从共享位置加载命令

#### agents

**类型**：字符串或字符串数组
**默认值**：`["./agents"]`
**示例**：`"./specialized-agents"`

包含代理定义的额外目录或文件。

**格式**：与 `commands` 字段相同

**使用场景**：
- 按专业方向分组代理
- 将通用代理与专用代理分离
- 从插件依赖项加载代理

#### hooks

**类型**：字符串（JSON 文件路径）或对象（内联配置）
**默认值**：`"./hooks/hooks.json"`

Hook 配置位置或内联定义。

**文件路径**：
```json
{
  "hooks": "./config/hooks.json"
}
```

**内联配置**：
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/validate.sh",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

**使用场景**：
- 简单插件：内联配置（< 50 行）
- 复杂插件：外部 JSON 文件
- 多组 hook：不同上下文使用独立文件

#### mcpServers

**类型**：字符串（JSON 文件路径）或对象（内联配置）
**默认值**：`./.mcp.json`

MCP 服务器配置位置或内联定义。

**文件路径**：
```json
{
  "mcpServers": "./.mcp.json"
}
```

**内联配置**：
```json
{
  "mcpServers": {
    "github": {
      "command": "node",
      "args": ["${CLAUDE_PLUGIN_ROOT}/servers/github-mcp.js"],
      "env": {
        "GITHUB_TOKEN": "${GITHUB_TOKEN}"
      }
    }
  }
}
```

**使用场景**：
- 简单插件：单个内联服务器（< 20 行）
- 复杂插件：外部 `.mcp.json` 文件
- 多个服务器：始终使用外部文件

## 路径解析

### 相对路径规则

组件字段中的所有路径必须遵循以下规则：

1. **必须是相对路径**：不允许绝对路径
2. **必须以 `./` 开头**：表示相对于插件根目录
3. **不能使用 `../`**：不允许访问父目录
4. **仅使用正斜杠**：即使在 Windows 上

**示例**：
- ✅ `"./commands"`
- ✅ `"./src/commands"`
- ✅ `"./configs/hooks.json"`
- ❌ `"/Users/name/plugin/commands"`
- ❌ `"commands"`（缺少 `./`）
- ❌ `"../shared/commands"`
- ❌ `".\\commands"`（反斜杠）

### 解析顺序

Claude Code 加载组件时：

1. **默认目录**：优先扫描标准位置
   - `./commands/`
   - `./agents/`
   - `./skills/`
   - `./hooks/hooks.json`
   - `./.mcp.json`

2. **自定义路径**：扫描清单中指定的路径
   - `commands` 字段中的路径
   - `agents` 字段中的路径
   - `hooks` 和 `mcpServers` 字段中的文件

3. **合并行为**：所有位置的组件均被加载
   - 不会相互覆盖
   - 所有发现的组件均注册
   - 名称冲突会导致错误

## 验证

### 清单验证

Claude Code 在插件加载时验证清单：

**语法验证**：
- 有效的 JSON 格式
- 无语法错误
- 正确的字段类型

**字段验证**：
- `name` 字段存在且格式有效
- `version` 遵循语义化版本（如存在）
- 路径是以 `./` 为前缀的相对路径
- URL 有效（如存在）

**组件验证**：
- 引用的路径存在
- Hook 和 MCP 配置有效
- 无循环依赖

### 常见验证错误

**名称格式无效**：
```json
{
  "name": "My Plugin"  // 包含空格
}
```
修复：使用 kebab-case
```json
{
  "name": "my-plugin"
}
```

**绝对路径**：
```json
{
  "commands": "/Users/name/commands"  // 绝对路径
}
```
修复：使用相对路径
```json
{
  "commands": "./commands"
}
```

**缺少 ./ 前缀**：
```json
{
  "hooks": "hooks/hooks.json"  // 无 ./ 前缀
}
```
修复：
```json
{
  "hooks": "./hooks/hooks.json"
}
```

**文件不存在**：
```json
{
  "hooks": "./hooks/hooks.json"  // 文件不存在
}
```
修复：创建文件或更正路径

## 最佳实践

1. **始终使用相对路径**：以 `./` 开头
2. **验证文件存在**：配置的路径必须实际存在
3. **使用语义化版本**：`"version": "1.0.0"`
4. **提供完整元数据**：name、version、description、author 都填写
5. **最小化自定义路径**：优先使用约定俗成的默认路径
6. **记录非标准配置**：在 README 中说明自定义路径原因

## 完整示例

```json
{
  "name": "my-plugin",
  "version": "1.2.0",
  "description": "一个功能完整的示例插件",
  "author": "开发者姓名",
  "commands": [
    "./commands",
    "./admin-commands"
  ],
  "agents": "./agents",
  "hooks": "./hooks/hooks.json",
  "mcp": "./mcp/mcp.json"
}
```

这是一个完整且有效的 `plugin.json` 配置，涵盖了所有主要组件类型。