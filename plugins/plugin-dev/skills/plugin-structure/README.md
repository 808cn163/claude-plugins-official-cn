---
name: plugin-structure
description: 当用户要求「创建插件」、「搭建插件框架」、「了解插件结构」、「组织插件组件」、「配置 plugin.json」、「使用 ${CLAUDE_PLUGIN_ROOT}」、「添加命令/代理/技能/hooks」、「配置自动发现」，或需要关于插件目录布局、清单配置、组件组织、文件命名规范或 Claude Code 插件架构最佳实践的指导时，应使用此技能。
version: 0.1.0
---

# Claude Code 插件结构

## 概述

Claude Code 插件遵循标准化目录结构，支持组件自动发现。掌握此结构有助于创建组织良好、易于维护且能与 Claude Code 无缝集成的插件。

**核心概念：**
- 约定式目录布局，支持自动发现
- 通过 `.claude-plugin/plugin.json` 进行清单驱动配置
- 基于组件的组织方式（命令、代理、技能、hooks）
- 使用 `${CLAUDE_PLUGIN_ROOT}` 进行可移植路径引用
- 显式加载与自动发现组件两种方式

## 目录结构

每个 Claude Code 插件都遵循以下组织模式：

```
plugin-name/
├── .claude-plugin/
│   └── plugin.json          # 必需：插件清单
├── commands/                 # 斜杠命令（.md 文件）
├── agents/                   # 子代理定义（.md 文件）
├── skills/                   # 代理技能（子目录）
│   └── skill-name/
│       └── SKILL.md         # 每个技能必需
├── hooks/
│   └── hooks.json           # 事件处理器配置
├── .mcp.json                # MCP 服务器定义
└── scripts/                 # 辅助脚本和工具
```

**关键规则：**

1. **清单位置**：`plugin.json` 清单必须位于 `.claude-plugin/` 目录中
2. **组件位置**：所有组件目录（commands、agents、skills、hooks）必须位于插件根目录，不能嵌套在 `.claude-plugin/` 内部
3. **可选组件**：仅为插件实际使用的组件创建目录
4. **命名规范**：所有目录和文件名使用 kebab-case

## 插件清单（plugin.json）

清单定义插件元数据和配置，位于 `.claude-plugin/plugin.json`：

### 必填字段

```json
{
  "name": "plugin-name"
}
```

**名称要求：**
- 使用 kebab-case 格式（小写加连字符）
- 在已安装插件中必须唯一
- 不含空格或特殊字符
- 示例：`code-review-assistant`、`test-runner`、`api-docs`

### 推荐元数据

```json
{
  "name": "plugin-name",
  "version": "1.0.0",
  "description": "插件用途的简要说明",
  "author": {
    "name": "作者姓名",
    "email": "author@example.com",
    "url": "https://example.com"
  },
  "homepage": "https://docs.example.com",
  "repository": "https://github.com/user/plugin-name",
  "license": "MIT",
  "keywords": ["testing", "automation", "ci-cd"]
}
```

**版本格式**：遵循语义化版本（MAJOR.MINOR.PATCH）
**关键词**：用于插件发现和分类

### 组件路径配置

为组件指定自定义路径（补充默认目录）：

```json
{
  "name": "plugin-name",
  "commands": "./custom-commands",
  "agents": ["./agents", "./specialized-agents"],
  "hooks": "./config/hooks.json",
  "mcpServers": "./.mcp.json"
}
```

**重要**：自定义路径是对默认路径的补充，而非替换。默认目录和自定义路径中的组件都会被加载。

**路径规则：**
- 必须相对于插件根目录
- 必须以 `./` 开头
- 不能使用绝对路径
- 支持数组指定多个位置

## 组件组织

### 命令

**位置**：`commands/` 目录
**格式**：带 YAML frontmatter 的 Markdown 文件
**自动发现**：`commands/` 中的所有 `.md` 文件自动加载

**示例结构**：
```
commands/
├── review.md        # /review 命令
├── test.md          # /test 命令
└── deploy.md        # /deploy 命令
```

**文件格式**：
```markdown
---
name: command-name
description: 命令描述
---

命令实现说明...
```

**使用方式**：命令作为原生斜杠命令集成到 Claude Code 中

### 代理

**位置**：`agents/` 目录
**格式**：带 YAML frontmatter 的 Markdown 文件
**自动发现**：`agents/` 中的所有 `.md` 文件自动加载

**示例结构**：
```
agents/
├── code-reviewer.md
├── test-generator.md
└── refactorer.md
```

**文件格式**：
```markdown
---
description: 代理角色和专长
capabilities:
  - 具体任务 1
  - 具体任务 2
---

详细代理说明和知识...
```

**使用方式**：用户可手动调用代理，或 Claude Code 根据任务上下文自动选择

### 技能

**位置**：`skills/` 目录，每个技能一个子目录
**格式**：每个技能位于独立目录中，包含 `SKILL.md` 文件
**自动发现**：技能子目录中的所有 `SKILL.md` 文件自动加载

**示例结构**：
```
skills/
├── api-testing/
│   ├── SKILL.md
│   ├── scripts/
│   │   └── test-runner.py
│   └── references/
│       └── api-spec.md
└── database-migrations/
    ├── SKILL.md
    └── examples/
        └── migration-template.sql
```

**SKILL.md 格式**：
```markdown
---
name: 技能名称
description: 何时使用此技能
version: 1.0.0
---

技能说明和指导...
```

**支持文件**：技能可在子目录中包含脚本、参考资料、示例或资源

**使用方式**：Claude Code 根据任务上下文与描述匹配，自动激活技能

### Hooks

**位置**：`hooks/hooks.json` 或内联在 `plugin.json` 中
**格式**：定义事件处理器的 JSON 配置
**注册**：插件启用时 hooks 自动注册

**示例结构**：
```
hooks/
├── hooks.json           # Hook 配置
└── scripts/
    ├── validate.sh      # Hook 脚本
    └── check-style.sh   # Hook 脚本
```

**配置格式**：
```json
{
  "PreToolUse": [{
    "matcher": "Write|Edit",
    "hooks": [{
      "type": "command",
      "command": "bash ${CLAUDE_PLUGIN_ROOT}/hooks/scripts/validate.sh",
      "timeout": 30
    }]
  }]
}
```

**可用事件**：PreToolUse、PostToolUse、Stop、SubagentStop、SessionStart、SessionEnd、UserPromptSubmit、PreCompact、Notification

**使用方式**：Hooks 响应 Claude Code 事件自动执行

### MCP 服务器

**位置**：插件根目录的 `.mcp.json` 或内联在 `plugin.json` 中
**格式**：MCP 服务器定义的 JSON 配置
**自动启动**：插件启用时服务器自动启动

**示例格式**：
```json
{
  "mcpServers": {
    "server-name": {
      "command": "node",
      "args": ["${CLAUDE_PLUGIN_ROOT}/servers/server.js"],
      "env": {
        "API_KEY": "${API_KEY}"
      }
    }
  }
}
```

**使用方式**：MCP 服务器与 Claude Code 的工具系统无缝集成

## 可移植路径引用

### ${CLAUDE_PLUGIN_ROOT}

所有插件内部路径引用都使用 `${CLAUDE_PLUGIN_ROOT}` 环境变量：

```json
{
  "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/run.sh"
}
```

**重要原因**：插件安装位置因以下因素而不同：
- 用户安装方式（市场、本地、npm）
- 操作系统约定
- 用户偏好

**适用场景**：
- Hook 命令路径
- MCP 服务器命令参数
- 脚本执行引用
- 资源文件路径

**绝对不要使用**：
- 硬编码绝对路径（`/Users/name/plugins/...`）
- 工作目录的相对路径（命令中的 `./scripts/...`）
- 主目录快捷方式（`~/plugins/...`）

### 路径解析规则

**在清单 JSON 字段中**（hooks、MCP 服务器）：
```json
"command": "${CLAUDE_PLUGIN_ROOT}/scripts/tool.sh"
```

**在组件文件中**（命令、代理、技能）：
```markdown
脚本路径：${CLAUDE_PLUGIN_ROOT}/scripts/helper.py
```

**在执行的脚本中**：
```bash
#!/bin/bash
# ${CLAUDE_PLUGIN_ROOT} 作为环境变量可用
source "${CLAUDE_PLUGIN_ROOT}/lib/common.sh"
```

## 文件命名规范

### 组件文件

**命令**：使用 kebab-case `.md` 文件
- `code-review.md` → `/code-review`
- `run-tests.md` → `/run-tests`
- `api-docs.md` → `/api-docs`

**代理**：使用描述角色的 kebab-case `.md` 文件
- `test-generator.md`
- `code-reviewer.md`
- `performance-analyzer.md`

**技能**：使用 kebab-case 目录名
- `api-testing/`
- `database-migrations/`
- `error-handling/`

### 支持文件

**脚本**：使用带适当扩展名的描述性 kebab-case 名称
- `validate-input.sh`
- `generate-report.py`
- `process-data.js`

**文档**：使用 kebab-case markdown 文件
- `api-reference.md`
- `migration-guide.md`
- `best-practices.md`

**配置**：使用标准名称
- `hooks.json`
- `.mcp.json`
- `plugin.json`

## 自动发现机制

Claude Code 自动发现并加载组件：

1. **插件清单**：插件启用时读取 `.claude-plugin/plugin.json`
2. **命令**：扫描 `commands/` 目录中的 `.md` 文件
3. **代理**：扫描 `agents/` 目录中的 `.md` 文件
4. **技能**：扫描 `skills/` 中包含 `SKILL.md` 的子目录
5. **Hooks**：从 `hooks/hooks.json` 或清单加载配置
6. **MCP 服务器**：从 `.mcp.json` 或清单加载配置

**发现时机**：
- 插件安装：组件向 Claude Code 注册
- 插件启用：组件变为可用状态
- 无需重启：更改在下次 Claude Code