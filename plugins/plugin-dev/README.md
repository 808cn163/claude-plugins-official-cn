# 插件开发工具包

一个全面的工具包，为开发 Claude Code 插件提供专家指导，涵盖钩子、MCP 集成、插件结构和市场发布等方面。

## 概述

plugin-dev 工具包提供七个专业技能，帮助您构建高质量的 Claude Code 插件：

1. **hook-development** - 高级钩子 API 和事件驱动自动化
2. **mcp-integration** - 模型上下文协议服务器集成
3. **plugin-structure** - 插件组织和清单配置
4. **plugin-settings** - 使用 .claude/plugin-name.local.md 文件的配置模式
5. **command-development** - 使用 frontmatter 和参数创建斜杠命令
6. **agent-development** - 使用 AI 辅助生成创建自主 Agent
7. **skill-development** - 创建具有渐进式披露和强触发条件的技能

每个技能均遵循最佳实践，采用渐进式披露：精简的核心文档、详细的参考资料、可运行的示例和实用脚本。

## 引导式工作流命令

### /plugin-dev:create-plugin

一个全面的端到端工作流命令，用于从头开始创建插件，类似于 feature-dev 工作流。

**8 阶段流程：**
1. **探索** - 了解插件目的和需求
2. **组件规划** - 确定所需的技能、命令、Agent、钩子、MCP
3. **详细设计** - 明确每个组件并解决歧义
4. **结构创建** - 建立目录和清单
5. **组件实现** - 使用 AI 辅助 Agent 创建每个组件
6. **验证** - 运行 plugin-validator 和特定组件检查
7. **测试** - 验证插件在 Claude Code 中正常运行
8. **文档** - 完善 README 并准备发布

**特性：**
- 在每个阶段提出澄清问题
- 自动加载相关技能
- 使用 agent-creator 进行 AI 辅助 Agent 生成
- 运行验证工具（validate-agent.sh、validate-hook-schema.sh 等）
- 遵循 plugin-dev 自身验证过的模式
- 引导完成测试和验证

**用法：**
```bash
/plugin-dev:create-plugin [可选描述]

# 示例：
/plugin-dev:create-plugin
/plugin-dev:create-plugin 一个用于管理数据库迁移的插件
```

使用此工作流可从概念到完成进行结构化、高质量的插件开发。

## 技能

### 1. hook-development

**触发短语：** "create a hook"、"add a PreToolUse hook"、"validate tool use"、"implement prompt-based hooks"、"${CLAUDE_PLUGIN_ROOT}"、"block dangerous commands"

**涵盖内容：**
- 基于提示的钩子（推荐），使用 LLM 进行决策
- 命令钩子，用于确定性验证
- 所有钩子事件：PreToolUse、PostToolUse、Stop、SubagentStop、SessionStart、SessionEnd、UserPromptSubmit、PreCompact、Notification
- 钩子输出格式和 JSON 模式
- 安全最佳实践和输入验证
- 使用 ${CLAUDE_PLUGIN_ROOT} 实现可移植路径

**资源：**
- 核心 SKILL.md（1,619 词）
- 3 个示例钩子脚本（validate-write、validate-bash、load-context）
- 3 份参考文档：模式、迁移、高级技术
- 3 个实用脚本：validate-hook-schema.sh、test-hook.sh、hook-linter.sh

**使用时机：** 在插件中创建事件驱动自动化、验证操作或执行策略时。

### 2. mcp-integration

**触发短语：** "add MCP server"、"integrate MCP"、"configure .mcp.json"、"Model Context Protocol"、"stdio/SSE/HTTP server"、"connect external service"

**涵盖内容：**
- MCP 服务器配置（.mcp.json 与 plugin.json）
- 所有服务器类型：stdio（本地）、SSE（托管/OAuth）、HTTP（REST）、WebSocket（实时）
- 环境变量扩展（${CLAUDE_PLUGIN_ROOT}、用户变量）
- 命令/Agent 中的 MCP 工具命名与使用
- 认证模式：OAuth、令牌、环境变量
- 集成模式和性能优化

**资源：**
- 核心 SKILL.md（1,666 词）
- 3 个示例配置（stdio、SSE、HTTP）
- 3 份参考文档：server-types（约 3,200 词）、authentication（约 2,800 词）、tool-usage（约 2,600 词）

**使用时机：** 将外部服务、API、数据库或工具集成到插件中时。

### 3. plugin-structure

**触发短语：** "plugin structure"、"plugin.json manifest"、"auto-discovery"、"component organization"、"plugin directory layout"

**涵盖内容：**
- 标准插件目录结构和自动发现
- plugin.json 清单格式及所有字段
- 组件组织（命令、Agent、技能、钩子）
- 全局使用 ${CLAUDE_PLUGIN_ROOT}
- 文件命名规范和最佳实践
- 最小、标准和高级插件模式

**资源：**
- 核心 SKILL.md（1,619 词）
- 3 个示例结构（最小、标准、高级）
- 2 份参考文档：component-patterns、manifest-reference

**使用时机：** 启动新插件、组织组件或配置插件清单时。

### 4. plugin-settings

**触发短语：** "plugin settings"、"store plugin configuration"、".local.md files"、"plugin state files"、"read YAML frontmatter"、"per-project plugin settings"

**涵盖内容：**
- .claude/plugin-name.local.md 配置模式
- YAML frontmatter + markdown 正文结构
- bash 脚本的解析技术（sed、awk、grep 模式）
- 临时激活的钩子（标志文件和快速退出）
- 来自 multi-agent-swarm 和 ralph-loop 插件的真实案例
- 原子文件更新和验证
- Gitignore 和生命周期管理

**资源：**
- 核心 SKILL.md（1,623 词）
- 3 个示例（read-settings 钩子、create-settings 命令、模板）
- 2 份参考文档：parsing-techniques、real-world-examples
- 2 个实用脚本：validate-settings.sh、parse-frontmatter.sh

**使用时机：** 使插件可配置、存储每个项目的状态或实现用户偏好时。

### 5. command-development

**触发短语：** "create a slash command"、"add a command"、"command frontmatter"、"define command arguments"、"organize commands"

**涵盖内容：**
- 斜杠命令结构和 Markdown 格式
- YAML frontmatter 字段（description、argument-hint、allowed-tools）
- 动态参数和文件引用
- 用于上下文的 Bash 执行
- 命令组织和命名空间
- 命令开发最佳实践

**资源：**
- 核心 SKILL.md（1,535 词）
- 示例和参考文档
- 命令组织模式

**使用时机：** 创建斜杠命令、定义命令参数或组织插件命令时。

### 6. agent-development

**触发短语：** "create an agent"、"add an agent"、"write a subagent"、"agent frontmatter"、"when to use description"、"agent examples"、"autonomous agent"

**涵盖内容：**
- Agent 文件结构（YAML frontmatter + 系统提示）
- 所有 frontmatter 字段（name、description、model、color、tools）
- 包含 `<example>` 块的描述格式，用于可靠触发
- 系统提示设计模式（分析、生成、验证、编排）
- 使用 Claude Code 验证过的提示进行 AI 辅助 Agent 生成
- 验证规则和最佳实践
- 完整的生产就绪 Agent 示例

**资源：**
- 核心 SKILL.md（1,438 词）
- 2 个示例：agent-creation-prompt（AI 辅助工作流）、complete-agent-examples（4 个完整 Agent）
- 3 份参考文档：agent-creation-system-prompt（来自 Claude Code）、system-prompt-design（约 4,000 词）、triggering-examples（约 2,500 词）
- 1 个实用脚本：validate-agent.sh

**使用时机：** 创建自主 Agent、定义 Agent 行为或实现 AI 辅助 Agent 生成时。

### 7. skill-development

**触发短语：** "create a skill"、"add a skill to plugin"、"write a new skill"、"improve skill description"、"organize skill content"

**涵盖内容：**
- 技能结构（带有 YAML frontmatter 的 SKILL.md）
- 渐进式披露原则（元数据 → SKILL.md → 资源）
- 包含特定短语的强触发描述
- 写作风格（祈使/不定式形式，第三人称）
- 捆绑资源组织（references/、examples/、scripts/）
- 技能创建工作流
- 基于适配为 Claude Code 插件的 skill-creator 方法论

**资源：**
- 核心 SKILL.md（1,232 词）
- 参考资料：skill-creator 方法论、plugin-dev 模式
- 示例：以 plugin-dev 自身的技能作为模板进行学习

**使用时机：** 为插件创建新技能或提升现有技能质量时。


## 安装

从 claude-code-marketplace