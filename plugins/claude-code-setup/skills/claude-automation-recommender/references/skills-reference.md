# 技能推荐

技能是包含工作流、参考资料和最佳实践的打包专业知识。在 `.claude/skills/<name>/SKILL.md` 中创建。技能可由 Claude 在相关时自动调用，或由用户通过 `/技能名` 直接调用。

部分预置技能可通过官方插件获取（通过 `/plugin install` 安装）。

**注意**：以下为常见模式。请使用网络搜索查找针对代码库工具和框架的特定技能创意。

---

## 官方插件中的可用技能

### 插件开发（plugin-dev）

| 技能 | 最适合 |
|------|--------|
| **skill-development** | 以正确结构创建新技能 |
| **hook-development** | 构建自动化钩子 |
| **command-development** | 创建斜杠命令 |
| **agent-development** | 构建专项子 Agent |
| **mcp-integration** | 将 MCP 服务器集成到插件中 |
| **plugin-structure** | 了解插件架构 |

### Git 工作流（commit-commands）

| 技能 | 最适合 |
|------|--------|
| **commit** | 创建规范的 git 提交信息 |
| **commit-push-pr** | 完整的提交、推送和 PR 工作流 |

### 前端（frontend-design）

| 技能 | 最适合 |
|------|--------|
| **frontend-design** | 创建精良的 UI 组件 |

**价值**：创造与众不同的高质量 UI，而非千篇一律的 AI 审美。

### 自动化规则（hookify）

| 技能 | 最适合 |
|------|--------|
| **writing-rules** | 为自动化创建 hookify 规则 |

### 功能开发（feature-dev）

| 技能 | 最适合 |
|------|--------|
| **feature-dev** | 端到端功能开发工作流 |

---

## 快速参考：官方插件技能

| 代码库信号 | 技能 | 插件 |
|------------|------|------|
| 构建插件 | skill-development | plugin-dev |
| Git 提交 | commit | commit-commands |
| React/Vue/Angular | frontend-design | frontend-design |
| 自动化规则 | writing-rules | hookify |
| 功能规划 | feature-dev | feature-dev |

---

## 自定义项目技能

在 `.claude/skills/<name>/SKILL.md` 中创建项目特定技能。

### 技能结构

```
.claude/skills/
└── my-skill/
    ├── SKILL.md           # 主指令（必需）
    ├── template.yaml      # 要应用的模板
    ├── scripts/
    │   └── validate.sh    # 要运行的脚本
    └── examples/          # 参考示例
```

### 前置元数据参考

```yaml
---
name: skill-name
description: 此技能的功能及使用时机
disable-model-invocation: true  # 仅用户可调用（用于有副作用的操作）
user-invocable: false           # 仅 Claude 可调用（用于背景知识）
allowed-tools: Read, Grep, Glob # 限制工具访问
context: fork                   # 在隔离的子 Agent 中运行
agent: Explore                  # 分叉时使用的 Agent 类型
---
```

### 调用控制

| 设置 | 用户 | Claude | 适用场景 |
|------|------|--------|----------|
| （默认） | ✓ | ✓ | 通用技能 |
| `disable-model-invocation: true` | ✓ | ✗ | 有副作用（部署、发送） |
| `user-invocable: false` | ✗ | ✓ | 背景知识 |

---

## 自定义技能示例

### 使用 OpenAPI 模板的 API 文档

应用 YAML 模板生成一致的 API 文档：

```
.claude/skills/api-doc/
├── SKILL.md
└── openapi-template.yaml
```

**SKILL.md：**
```yaml
---
name: api-doc
description: 为接口生成 OpenAPI 文档。在为 API 路由编写文档时使用。
---

为 $ARGUMENTS 处的接口生成 OpenAPI 文档。

使用 [openapi-template.yaml](openapi-template.yaml) 作为结构模板。

1. 读取接口代码
2. 提取路径、方法、参数、请求/响应 Schema
3. 将实际值填入模板
4. 输出完成的 YAML
```

**openapi-template.yaml：**
```yaml
paths:
  /{path}:
    {method}:
      summary: ""
      description: ""
      parameters: []
      requestBody:
        content:
          application/json:
            schema: {}
      responses:
        "200":
          description: ""
          content:
            application/json:
              schema: {}
```

---

### 带脚本的数据库迁移生成器

使用内置脚本生成并验证迁移：

```
.claude/skills/create-migration/
├── SKILL.md
└── scripts/
    └── validate-migration.sh
```

**SKILL.md：**
```yaml
---
name: create-migration
description: 创建数据库迁移文件
disable-model-invocation: true
allowed-tools: Read, Write, Bash
---

为以下内容创建迁移：$ARGUMENTS

1. 在 `migrations/` 中生成带时间戳前缀的迁移文件
2. 包含 up 和 down 函数
3. 运行验证：`bash ~/.claude/skills/create-migration/scripts/validate-migration.sh`
4. 报告发现的问题
```

**scripts/validate-migration.sh：**
```bash
#!/bin/bash
# 验证迁移语法
npx prisma validate 2>&1 || echo "验证失败"
```

---

### 带示例的测试生成器

按照项目规范生成测试：

```
.claude/skills/gen-test/
├── SKILL.md
└── examples/
    ├── unit-test.ts
    └── integration-test.ts
```

**SKILL.md：**
```yaml
---
name: gen-test
description: 按照项目规范为文件生成测试
disable-model-invocation: true
---

为以下文件生成测试：$ARGUMENTS

参考这些示例了解预期模式：
- 单元测试：[examples/unit-test.ts](examples/unit-test.ts)
- 集成测试：[examples/integration-test.ts](examples/integration-test.ts)

1. 分析源文件
2. 确定要测试的函数/方法
3. 按照项目规范生成测试
4. 放置到适当的测试目录
```

---

### 带模板的组件生成器

从模板脚手架新组件：

```
.claude/skills/new-component/
├── SKILL.md
└── templates/
    ├── component.tsx.template
    ├── component.test.tsx.template
    └── component.stories.tsx.template
```

**SKILL.md：**
```yaml
---
name: new-component
description: 脚手架新的 React 组件，包含测试和 Stories
disable-model-invocation: true
---

创建组件：$ARGUMENTS

使用 [templates/](templates/) 目录中的模板：
1. 从 component.tsx.template 生成组件
2. 从 component.test.tsx.template 生成测试
3. 从 component.stories.tsx.template 生成 Storybook Story

将 {{ComponentName}} 替换为 PascalCase 名称。
将 {{component-name}} 替换为 kebab-case 名称。
```

---

### 带检查清单的 PR 审查

按照项目专属检查清单审查 PR：

```
.claude/skills/pr-check/
├── SKILL.md
└── checklist.md
```

**SKILL.md：**
```yaml
---
name: pr-check
description: 按照项目检查清单审查 PR
disable-model-invocation: true
context: fork
---

## PR 上下文
- 差异：!`gh pr diff`
- 描述：!`gh pr view`

按照 [checklist.md](checklist.md) 进行审查。

对每个条目，标记 ✅ 或 ❌ 并附说明。
```

**checklist.md：**
```markdown
## PR 检查清单

- [ ] 为新功能添加了测试
- [ ] 无 console.log 语句
- [ ] 错误处理包含面向用户的提示信息
- [ ] API 变更向后兼容
- [ ] 数据库迁移可回滚
```

---

### 发布说明生成器

从 git 历史生成发布说明：

**SKILL.md：**
```yaml
---
name: release-notes
description: 从上个 tag 以来的提交生成发布说明
disable-model-invocation: true
---

## 近期变更
- 上个 tag 以来的提交：!`git log $(git describe --tags --abbrev=0)..HEAD --oneline`
- 上个 tag：!`git describe --tags --abbrev=0`

生成发布说明：
1. 按类型分组提交（feat、fix、docs 等）
2. 撰写用户友好的描述
3. 突出显示破坏性变更
4. 格式化为 Markdown
```

---

### 项目规范（仅 Claude 调用）

Claude 自动应用的背景知识：

**SKILL.md：**
```yaml
---
name: project-conventions
description: 本项目的代码风格和规范。编写或审查代码时应用。
user-invocable: false
---

## 命名规范
- React 组件：PascalCase
- 工具函数：camelCase
- 常量：UPPER_SNAKE_CASE
- 文件名：kebab-case

## 模式
- 可失败操作使用 `Result<T, E>`，而非抛出异常
- 优先组合而非继承
- 所有 API 响应使用 `{ data, error, meta }` 结构

## 禁止事项
- 禁止使用 `any` 类型
- 生产代码中禁止 `console.log`
- 禁止同步文件 I/O
```

---

### 环境配置

引导新开发者完成配置：

```
.claude/skills/setup-dev/
├── SKILL.md
└── scripts/
    └── check-prerequisites.sh
```

**SKILL.md：**
```yaml
---
name: setup-dev
description: 为新贡献者配置开发环境
disable-model-invocation: true
---

配置开发环境：

1. 检查前置条件：`bash scripts/check-prerequisites.sh`
2. 安装依赖：`npm install`
3. 复制环境模板：`cp .env.example .env`
4. 配置数据库：`npm run db:setup`
5. 验证配置：`npm test`

报告遇到的任何问题。
```

---

## 参数模式

| 模式 | 含义 | 示例 |
|------|------|------|
| `$ARGUMENTS` | 所有参数作为字符串 | `/deploy staging` → "staging" |

如果技能中没有 `$ARGUMENTS`，参数将以 `ARGUMENTS: <value>` 的形式追加。

## 动态上下文注入

使用 `!`command`` 在技能运行前注入实时数据：

```yaml
## 当前状态
- 分支：!`git branch --show-current`
- 状态：!`git status --short`
```

命令输出会在 Claude 看到技能内容之前替换占位符。
