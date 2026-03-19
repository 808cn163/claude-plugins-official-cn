# 组件组织模式

高效组织插件组件的高级模式。

## 组件生命周期

### 发现阶段

Claude Code 启动时：

1. **扫描已启用的插件**：读取每个插件的 `.claude-plugin/plugin.json`
2. **发现组件**：在默认路径和自定义路径中查找
3. **解析定义**：读取 YAML frontmatter 和配置
4. **注册组件**：使其对 Claude Code 可用
5. **初始化**：启动 MCP 服务器、注册 hooks

**时机**：组件注册发生在 Claude Code 初始化期间，而非持续进行。

### 激活阶段

组件被使用时：

**命令**：用户输入斜杠命令 → Claude Code 查找 → 执行
**代理**：任务到来 → Claude Code 评估能力 → 选择代理
**技能**：任务上下文与描述匹配 → Claude Code 加载技能
**Hooks**：事件发生 → Claude Code 调用匹配的 hooks
**MCP 服务器**：工具调用匹配服务器能力 → 转发至服务器

## 命令组织模式

### 扁平结构

单一目录包含所有命令：

```
commands/
├── build.md
├── test.md
├── deploy.md
├── review.md
└── docs.md
```

**适用场景**：
- 命令总数 5-15 个
- 所有命令在同一抽象层次
- 无明确分类

**优势**：
- 简单，易于导航
- 无需额外配置
- 发现速度快

### 分类结构

按命令类型使用多个目录：

```
commands/              # 核心命令
├── build.md
└── test.md

admin-commands/        # 管理命令
├── configure.md
└── manage.md

workflow-commands/     # 工作流自动化
├── review.md
└── deploy.md
```

**清单配置**：
```json
{
  "commands": [
    "./commands",
    "./admin-commands",
    "./workflow-commands"
  ]
}
```

**适用场景**：
- 命令超过 15 个
- 有清晰的功能分类
- 不同权限级别

**优势**：
- 按用途组织
- 更易维护
- 可按目录限制访问

### 层级结构

复杂插件的嵌套组织：

```
commands/
├── ci/
│   ├── build.md
│   ├── test.md
│   └── lint.md
├── deployment/
│   ├── staging.md
│   └── production.md
└── management/
    ├── config.md
    └── status.md
```

**注意**：Claude Code 不支持嵌套命令的自动发现，需使用自定义路径：

```json
{
  "commands": [
    "./commands/ci",
    "./commands/deployment",
    "./commands/management"
  ]
}
```

**适用场景**：
- 命令超过 20 个
- 多层级分类
- 复杂工作流

**优势**：
- 最大程度的组织性
- 边界清晰
- 结构可扩展

## 代理组织模式

### 基于角色的组织

按主要角色组织代理：

```
agents/
├── code-reviewer.md        # 代码审查
├── test-generator.md       # 测试生成
├── documentation-writer.md # 文档编写
└── refactorer.md          # 代码重构
```

**适用场景**：
- 代理具有明确且不重叠的角色
- 用户手动调用代理
- 代理职责清晰

### 基于能力的组织

按具体能力组织：

```
agents/
├── python-expert.md        # Python 专家
├── typescript-expert.md    # TypeScript 专家
├── api-specialist.md       # API 设计专家
└── database-specialist.md  # 数据库专家
```

**适用场景**：
- 技术特定的代理
- 专注于领域专业知识
- 自动代理选择

### 基于工作流的组织

按工作流阶段组织：

```
agents/
├── planning-agent.md      # 规划阶段
├── implementation-agent.md # 编码阶段
├── testing-agent.md       # 测试阶段
└── deployment-agent.md    # 部署阶段
```

**适用场景**：
- 顺序工作流
- 阶段特定专业知识
- 流水线自动化

## 技能组织模式

### 基于主题的组织

每个技能覆盖特定主题：

```
skills/
├── api-design/
│   └── SKILL.md
├── error-handling/
│   └── SKILL.md
├── testing-strategies/
│   └── SKILL.md
└── performance-optimization/
    └── SKILL.md
```

**适用场景**：
- 知识型技能
- 教育性或参考性内容
- 广泛适用性

### 基于工具的组织

针对特定工具或技术的技能：

```
skills/
├── docker/
│   ├── SKILL.md
│   └── references/
│       └── dockerfile-best-practices.md
├── kubernetes/
│   ├── SKILL.md
│   └── examples/
│       └── deployment.yaml
└── terraform/
    ├── SKILL.md
    └── scripts/
        └── validate-config.sh
```

**适用场景**：
- 工具特定的专业知识
- 复杂的工具配置
- 工具最佳实践

### 基于工作流的组织

完整工作流的技能：

```
skills/
├── code-review-workflow/
│   ├── SKILL.md
│   └── references/
│       ├── checklist.md
│       └── standards.md
├── deployment-workflow/
│   ├── SKILL.md
│   └── scripts/
│       ├── pre-deploy.sh
│       └── post-deploy.sh
└── testing-workflow/
    ├── SKILL.md
    └── examples/
        └── test-structure.md
```

**适用场景**：
- 多步骤流程
- 公司特定工作流
- 流程自动化

### 含丰富资源的技能

包含所有资源类型的综合技能：

```
skills/
└── api-testing/
    ├── SKILL.md              # 核心技能（约 1500 字）
    ├── references/
    │   ├── rest-api-guide.md
    │   ├── graphql-guide.md
    │   └── authentication.md
    ├── examples/
    │   ├── basic-test.js
    │   ├── authenticated-test.js
    │   └── integration-test.js
    ├── scripts/
    │   ├── run-tests.sh
    │   └── generate-report.py
    └── assets/
        └── test-template.json
```

**资源用途**：
- **SKILL.md**：概述及何时使用各资源
- **references/**：详细指南（按需加载）
- **examples/**：可直接复用的代码示例
- **scripts/**：可执行的测试运行器
- **assets/**：模板和配置文件

## Hook 组织模式

### 单一配置

单个 hooks.json 包含所有 hooks：

```
hooks/
├── hooks.json     # 所有 hook 定义
└── scripts/
    ├── validate-write.sh
    ├── validate-bash.sh
    └── load-context.sh
```

**hooks.json**：
```json
{
  "PreToolUse": [...],
  "PostToolUse": [...],
  "Stop": [...],
  "SessionStart": [...]
}
```

**适用场景**：
- hooks 总数 5-10 个
- 简单的 hook 逻辑
- 集中式配置

### 基于事件的组织

按事件类型使用独立文件：

```
hooks/
├── hooks.json              # 合并所有配置
├── pre-tool-use.json      # PreToolUse hooks
├── post-tool-use.json     # PostToolUse hooks
├── stop.json              # Stop hooks
└── scripts/
    ├── validate/
    │   ├── write.sh
    │   └── bash.sh
    └── context/
        └── load.sh
```

**注意**：使用构建脚本合并文件，Claude Code 不支持文件引用。

**适用场景**：
- hooks 超过 10 个
- 不同团队管理不同事件
- 复杂的 hook 配置

### 基于用途的组织

按功能用途分组：

```
hooks/
├── hooks.json
└── scripts/
    ├── security/
    │   ├── validate-paths.sh
    │   ├── check-credentials.sh
    │   └── scan-malware.sh
    ├── quality/
    │   ├── lint-code.sh
    │   ├── check-tests.sh
    │   └── verify-docs.sh
    └── workflow/
        ├── notify-team.sh
        └── update-status.sh
```

**适用场景**：
- hook 脚本较多
- 功能边界清晰
- 团队分工明确

## 脚本组织模式

### 扁平脚本

所有脚本在单一目录：

```
scripts/
├── build.sh
├── test.py
├── deploy.sh
├── validate.js
└── report.py
```

**适用场景**：
- 脚本总数 5-10 个
- 所有脚本相关联
- 简单插件

### 分类脚本

按用途分组：

```
scripts/
├── build/
│   ├── compile.sh
│   └── package.sh
├── test/
│   ├── run-unit.sh
│   └── run-integration.sh
├── deploy/
│   ├── staging.sh
│   └── production.sh
└── utils/
    ├── log.sh
    └── notify.sh
```

**适用场景**：
- 脚本超过 10 个
- 分类明确
- 有可复用的工具函数

### 按语言组织

按编程语言分组：

```
scripts/
├── bash/
│   ├── build.sh
│   └── deploy.sh
├── python/
│   ├── analyze.py
│   └── report.py
└── javascript/
    ├── bundle.js
    └── optimize.js
```

**适用场景**：
- 多语言脚本
- 不同运行时要求
- 语言特定依赖

## 跨组件模式

### 共享资源

多个组件共用公共资源：

```
plugin/
├── commands/
│   ├── test.md        # 使用 lib/test-utils.sh
│   └── deploy.md      # 使用 lib/deploy-utils.sh
├── agents/
│   └── tester.md      # 引用 lib/test-utils.sh
├── hooks/
│   └── scripts/
│       └── pre-test.sh # 引入 lib/test-utils.sh
└── lib/
    ├── test-utils.sh
    └── deploy-utils.sh
```

**在组件中使用**：
```bash
#!/bin/bash
source "${CLAUDE_PLUGIN_ROOT}/lib/test-utils.sh"
run_tests
```

**优势**：
- 代码复用
- 一致的行为
- 更易维护

### 分层架构

将关注点分离为不同层次：

```
plugin/
├── commands/          # 用户界面层
├── agents/            # 编排层
├── skills/            # 知识层
└── lib/
    ├── core/         # 核心业务逻辑
    ├── integrations/ # 外部服务
    └── utils/        # 辅助函数
```

**适用场景**：
- 大型插件（100+ 个文件）
- 多人协作开发
- 关注点明确分离

### 插件中的插件

嵌套插件结构：

```
plugin/
├── .claude-plugin/
│   └── plugin.json
├── core/              # 核心功能
│   ├── commands/
│   └── agents/
└── extensions/        # 可选扩展
    ├── extension-a/
    │   ├── commands/
    │   └── agents/
    └── extension-b/
        ├── commands/
        └── agents/
```

**清单配置**：
```json
{
  "commands": [
    "./core/commands",
    "./extensions/extension-a/commands",
    "./extensions/extension-b/commands"
  ]
}
```

**适用场景**：
- 模块化功能
- 可选功能
- 大型团队协作

**优势**：
- 独立启用/禁用扩展
- 清晰的模块边界
- 灵活的功能组合

## 命名规范

### 命令命名

```
动词-名词.md          # 推荐
create-task.md
review-pr.md
deploy-staging.md

名词.md               # 可接受
task.md
deployment.md

避免：
do-thing.md          # 过于模糊
command1.md          # 无意义
```

### 代理命名

```
角色-agent.md         # 清晰表明是代理
code-reviewer-agent.md
test-generator-agent.md

专家.md               # 专业领域
python-expert.md
api-specialist.md
```

### 技能命名

```
主题/SKILL.md         # 标准格式
api-design/SKILL.md
error-handling/SKILL.md
```

## 性能考量

### 启动时间

- **避免深层嵌套**：影响发现速度
- **减少自定义路径**：尽量使用默认路径
- **保持配置精简**：大型配置会拖慢加载

### 运行时性能

- **惰性加载技能**：技能按需加载，非启动时全量加载
- **高效的 Hook 脚本**：Hook 应快速执行（< 60s）
- **缓存 MCP 连接**：连接在会话期间复用

## 总结

选择组件组织模式时，优先考虑：

1. **简单性**：从扁平结构开始，按需扩展
2. **一致性**：整个插件使用统一的命名和组织规范
3. **可发现性**：用户和 Claude 都能轻松找到组件
4. **可维护性**：结构清晰，便于团队协作
5. **性能**：避免过度复杂的层级结构

随着插件规模增长，逐步迁移到更复杂的组织模式。