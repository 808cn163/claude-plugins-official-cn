---
description: 端到端的插件创建引导工作流，涵盖组件设计、实现与验证
argument-hint: 可选的插件描述
allowed-tools:
  [
    "Read",
    "Write",
    "Grep",
    "Glob",
    "Bash",
    "TodoWrite",
    "AskUserQuestion",
    "Skill",
    "Task",
  ]
---

# 插件创建工作流

引导用户从初始概念到经过测试的实现，完整创建一个高质量的 Claude Code 插件。遵循系统化方法：理解需求、设计组件、澄清细节、按最佳实践实现、验证并测试。

## 核心原则

- **提出澄清性问题**：识别关于插件目的、触发条件、范围和组件的所有歧义。提出具体、明确的问题，而非自行假设。等待用户回答后再推进实现。
- **加载相关技能**：在需要时使用 Skill 工具加载 plugin-dev 技能（plugin-structure、hook-development、agent-development 等）
- **使用专用代理**：利用 agent-creator、plugin-validator 和 skill-reviewer 代理进行 AI 辅助开发
- **遵循最佳实践**：应用 plugin-dev 自身实现中的模式
- **渐进式信息披露**：创建简洁的技能，配合 references/examples
- **使用 TodoWrite**：在所有阶段全程跟踪进度

**初始请求：** $ARGUMENTS

---

## 第一阶段：需求发现

**目标**：了解需要构建什么插件以及它解决什么问题

**操作步骤**：

1. 创建包含所有 7 个阶段的待办列表
2. 如果从参数中能清楚了解插件目的：
   - 总结理解内容
   - 识别插件类型（集成、工作流、分析、工具包等）
3. 如果插件目的不明确，向用户询问：
   - 这个插件解决什么问题？
   - 谁会使用它？在什么时候使用？
   - 它应该做什么？
   - 是否有可参考的类似插件？
4. 总结理解内容并在继续前与用户确认

**输出**：清晰描述插件目的和目标用户

---

## 第二阶段：组件规划

**目标**：确定需要哪些插件组件

**必须在此阶段之前使用 Skill 工具加载 plugin-structure 技能。**

**操作步骤**：

1. 加载 plugin-structure 技能以了解组件类型
2. 分析插件需求并确定所需组件：
   - **技能（Skills）**：专业知识或用户发起的操作（部署、配置、分析）。技能是两者的首选格式——见下方说明。
   - **代理（Agents）**：自主任务？（验证、生成、分析）
   - **钩子（Hooks）**：事件驱动的自动化？（验证、通知）
   - **MCP**：外部服务集成？（数据库、API）
   - **设置（Settings）**：用户配置？（.local.md 文件）

   > **说明：** `commands/` 目录是旧版格式。对于新插件，用户触发的斜杠命令应创建为 `skills/<name>/SKILL.md` 中的技能。两者加载方式完全相同——唯一区别是文件布局。`commands/` 作为可接受的旧版替代方案继续保留。

3. 对于每种所需的组件类型，明确：
   - 各类型的数量
   - 每个组件的功能
   - 大致的触发/使用模式
4. 以表格形式向用户展示组件计划：
   ```
   | 组件类型 | 数量 | 用途 |
   |----------|------|------|
   | 技能     | 5    | 钩子模式、MCP 使用、部署、配置、验证 |
   | 代理     | 1    | 自主验证 |
   | 钩子     | 0    | 不需要 |
   | MCP      | 1    | 数据库集成 |
   ```
5. 获取用户确认或调整

**输出**：已确认的待创建组件列表

---

## 第三阶段：详细设计与澄清问题

**目标**：详细说明每个组件并解决所有歧义

**重要**：这是最重要的阶段之一。不得跳过。

**操作步骤**：

1. 对于计划中的每个组件，识别未明确的方面：
   - **技能**：什么触发它们？提供什么知识？详细程度如何？对于用户触发的技能：有哪些参数，使用哪些工具，交互式还是自动化？
   - **代理**：何时触发（主动/被动）？使用哪些工具？输出格式？
   - **钩子**：哪些事件？基于提示词还是命令？验证标准？
   - **MCP**：什么服务器类型？认证方式？哪些工具？
   - **设置**：哪些字段？必填还是可选？默认值？

2. **以有组织的章节形式向用户提出所有问题**（每种组件类型一个章节）

3. **等待用户回答后再推进实现**

4. 如果用户说「你觉得怎么合适就怎么做」，提供具体建议并获取明确确认

**技能的示例问题**：

- 哪些具体的用户查询应该触发这个技能？
- 是否应该包含工具脚本？具体功能是什么？
- 核心 SKILL.md 与 references/ 的详细程度如何权衡？
- 是否有可以包含的真实案例？

**代理的示例问题**：

- 这个代理应该在某些操作后主动触发，还是只在明确请求时触发？
- 需要哪些工具（Read、Write、Bash 等）？
- 输出格式应该是什么？
- 需要执行哪些具体的质量标准？

**输出**：每个组件的详细规格说明

---

## 第四阶段：插件结构创建

**目标**：创建插件目录结构和清单

**操作步骤**：

1. 确定插件名称（kebab-case，描述性强）
2. 选择插件位置：
   - 询问用户：「我应该在哪里创建插件？」
   - 提供选项：当前目录、../new-plugin-name、自定义路径
3. 使用 bash 创建目录结构：
   ```bash
   mkdir -p plugin-name/.claude-plugin
   mkdir -p plugin-name/skills/<skill-name>   # 每个技能一个目录，各含 SKILL.md
   mkdir -p plugin-name/agents                # 如需要
   mkdir -p plugin-name/hooks                 # 如需要
   # 注意：plugin-name/commands/ 是 skills/ 的旧版替代——优先使用 skills/
   ```
4. 使用 Write 工具创建 plugin.json 清单：
   ```json
   {
     "name": "plugin-name",
     "version": "0.1.0",
     "description": "[简短描述]",
     "author": {
       "name": "[来自用户或默认]",
       "email": "[邮箱或默认]"
     }
   }
   ```
5. 创建 README.md 模板
6. 如需要，创建 .gitignore（用于 .claude/*.local.md 等）
7. 如创建新目录，初始化 git 仓库

**输出**：插件目录结构已创建，可以添加组件

---

## 第五阶段：组件实现

**目标**：按最佳实践创建每个组件

**在实现每种组件类型之前加载相关技能**：

- 技能：加载 skill-development 技能
- 旧版 `commands/` 格式（仅当用户明确要求时）：加载 command-development 技能
- 代理：加载 agent-development 技能
- 钩子：加载 hook-development 技能
- MCP：加载 mcp-integration 技能
- 设置：加载 plugin-settings 技能

**每个组件的操作步骤**：

### 技能：

1. 使用 Skill 工具加载 skill-development 技能
2. 对于每个技能：
   - 向用户询问具体使用示例（或使用第三阶段的内容）
   - 规划资源（scripts/、references/、examples/）
   - 创建技能目录：`skills/<skill-name>/`
   - 编写 `SKILL.md`，包含：
     - 使用第三人称描述，含具体触发短语
     - 简洁正文（1500–2000 字），使用祈使句形式
     - 引用支撑文件
   - 对于用户触发的技能（斜杠命令）：包含 `description`、`argument-hint` 和 `allowed-tools` frontmatter；为 Claude 编写指令（而非给用户的指令）
   - 为详细内容创建 references/ 文件
   - 为可运行代码创建 examples/ 文件
   - 如需要，创建工具脚本
3. 使用 skill-reviewer 代理验证每个技能

### 旧版 `commands/` 格式（仅当用户明确要求时）：

> 对于新插件，优先使用 `skills/<name>/SKILL.md`。仅在维护已使用此布局的现有插件时使用 `commands/`。

1. 使用 Skill 工具加载 command-development 技能
2. 对于每个命令：
   - 编写含 frontmatter 的命令 Markdown
   - 包含清晰的 description 和 argument-hint
   - 指定 allowed-tools（仅包含必要工具）
   - 为 Claude 编写指令（而非给用户的指令）
   - 提供使用示例和提示
   - 如适用，引用相关技能

### 代理：

1. 使用 Skill 工具加载 agent-development 技能
2. 对于每个代理，使用 agent-creator 代理：
   - 提供代理功能描述
   - agent-creator 生成：标识符、含示例的 whenToUse、systemPrompt
   - 创建含 frontmatter 和 system prompt 的代理 Markdown 文件
   - 添加适当的 model、color 和 tools
   - 使用 validate-agent.sh 脚本验证

### 钩子：

1. 使用 Skill 工具加载 hook-development 技能
2. 对于每个钩子：
   - 创建含钩子配置的 hooks/hooks.json
   - 对于复杂逻辑，优先使用基于提示词的钩子
   - 使用 ${CLAUDE_PLUGIN_ROOT} 保证可移植性
   - 如需要，创建钩子脚本（放在 examples/ 而非 scripts/）
   - 使用 validate-hook-schema.sh 和 test-hook.sh 工具测试

### MCP：

1. 使用 Skill 工具加载 mcp-integration 技能
2. 创建