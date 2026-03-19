# 命令开发技能

关于创建 Claude Code 斜杠命令的全面指南，包括文件格式、frontmatter 选项、动态参数和最佳实践。

## 概述

本技能提供以下方面的知识：
- 斜杠命令的文件格式与结构
- YAML frontmatter 配置字段
- 动态参数（$ARGUMENTS、$1、$2 等）
- 使用 @ 语法的文件引用
- 使用 !` 语法的 Bash 执行
- 命令组织与命名空间
- 命令开发最佳实践
- 插件专属功能（${CLAUDE_PLUGIN_ROOT}、插件模式）
- 与插件组件的集成（agent、技能、钩子）
- 验证模式与错误处理

## 技能结构

### SKILL.md（约 2,470 字）

核心技能内容，涵盖：

**基础知识：**
- 命令基础与位置
- 文件格式（Markdown，可选 frontmatter）
- YAML frontmatter 字段概述
- 动态参数（$ARGUMENTS 和位置参数）
- 文件引用（@ 语法）
- Bash 执行（!` 语法）
- 命令组织模式
- 最佳实践与常用模式
- 故障排除

**插件专属：**
- ${CLAUDE_PLUGIN_ROOT} 环境变量
- 插件命令发现与组织
- 插件命令模式（配置型、模板型、多脚本型）
- 与插件组件的集成（agent、技能、钩子）
- 验证模式（参数、文件、资源、错误处理）

### 参考文档

详细技术文档：

- **frontmatter-reference.md**：完整的 YAML frontmatter 字段规范
  - 所有字段的描述、类型和默认值
  - 各字段的使用时机
  - 示例与最佳实践
  - 验证与常见错误

- **plugin-features-reference.md**：插件专属命令功能
  - 插件命令发现与组织
  - ${CLAUDE_PLUGIN_ROOT} 环境变量用法
  - 插件命令模式（配置型、模板型、多脚本型）
  - 与插件 agent、技能和钩子的集成
  - 验证模式与错误处理

### 示例

实用命令示例：

- **simple-commands.md**：10 个完整命令示例
  - 代码审查命令
  - 测试命令
  - 部署命令
  - 文档生成器
  - Git 集成命令
  - 分析与研究命令

- **plugin-commands.md**：10 个插件专属命令示例
  - 带脚本的简单插件命令
  - 多脚本工作流
  - 基于模板的生成
  - 配置驱动的部署
  - Agent 与技能集成
  - 多组件工作流
  - 带验证的输入命令
  - 环境感知命令

## 技能触发时机

当用户进行以下操作时，Claude Code 会激活此技能：
- 询问「创建斜杠命令」或「添加命令」
- 需要「编写自定义命令」
- 想要「定义命令参数」
- 询问「命令 frontmatter」或 YAML 配置
- 需要「组织命令」或使用命名空间
- 想创建带文件引用的命令
- 询问「命令中的 bash 执行」
- 需要命令开发最佳实践

## 渐进式信息披露

本技能采用渐进式信息披露：

1. **SKILL.md**（约 2,470 字）：核心概念、常用模式和插件功能概述
2. **参考文档**（共约 13,500 字）：详细规范
   - frontmatter-reference.md（约 1,200 字）
   - plugin-features-reference.md（约 1,800 字）
   - interactive-commands.md（约 2,500 字）
   - advanced-workflows.md（约 1,700 字）
   - testing-strategies.md（约 2,200 字）
   - documentation-patterns.md（约 2,000 字）
   - marketplace-considerations.md（约 2,200 字）
3. **示例**（共约 6,000 字）：完整可运行的命令示例
   - simple-commands.md
   - plugin-commands.md

Claude 会根据任务需要按需加载参考文档和示例。

## 命令基础快速参考

### 文件格式

```markdown
---
description: 简短描述
argument-hint: [arg1] [arg2]
allowed-tools: Read, Bash(git:*)
---

命令提示内容，包含：
- 参数：$1, $2, 或 $ARGUMENTS
- 文件：@path/to/file
- Bash：!`command here`
```

### 位置

- **项目级**：`.claude/commands/`（与团队共享）
- **个人级**：`~/.claude/commands/`（你的个人命令）
- **插件级**：`plugin-name/commands/`（插件专属）

### 关键特性

**动态参数：**
- `$ARGUMENTS` - 所有参数合并为单个字符串
- `$1`、`$2`、`$3` - 位置参数

**文件引用：**
- `@path/to/file` - 包含文件内容

**Bash 执行：**
- `` !`command` `` - 执行并包含输出

## Frontmatter 字段快速参考

| 字段 | 用途 | 示例 |
|------|------|------|
| `description` | /help 中显示的简短描述 | `"审查代码问题"` |
| `allowed-tools` | 限制工具访问 | `Read, Bash(git:*)` |
| `model` | 指定模型 | `sonnet`、`opus`、`haiku` |
| `argument-hint` | 说明参数 | `[pr-number] [priority]` |
| `disable-model-invocation` | 仅手动调用的命令 | `true` |

## 常用模式

### 简单审查命令

```markdown
---
description: 审查代码问题
---

审查此代码的质量和潜在缺陷。
```

### 带参数的命令

```markdown
---
description: 部署到环境
argument-hint: [environment] [version]
---

将版本 $2 部署到 $1 环境
```

### 带文件引用的命令

```markdown
---
description: 为文件生成文档
argument-hint: [file-path]
---

为 @$1 生成文档
```

### 带 Bash 执行的命令

```markdown
---
description: 显示 Git 状态
allowed-tools: Bash(git:*)
---

当前状态：!`git status`
最近提交：!`git log --oneline -5`
```

## 开发工作流

1. **设计命令：**
   - 明确目的和范围
   - 确定所需参数
   - 识别需要的工具

2. **创建文件：**
   - 选择合适的位置
   - 以命令名创建 `.md` 文件
   - 编写基础提示

3. **添加 frontmatter：**
   - 从最小配置开始（仅 description）
   - 按需添加字段（allowed-tools 等）
   - 用 argument-hint 说明参数

4. **测试命令：**
   - 用 `/command-name` 调用
   - 验证参数是否生效
   - 检查 bash 执行
   - 测试文件引用

5. **完善：**
   - 提升提示清晰度
   - 处理边界情况
   - 在注释中添加示例
   - 记录依赖要求

## 最佳实践摘要

1. **单一职责**：一个命令，一个明确目的
2. **清晰描述**：在 `/help` 中易于发现
3. **说明参数**：始终使用 argument-hint
4. **最小工具集**：使用最严格的 allowed-tools
5. **全面测试**：验证所有功能正常运行
6. **添加注释**：解释复杂逻辑
7. **处理错误**：考虑参数/文件缺失的情况

## 状态

**已完成的增强：**
- 插件命令模式（${CLAUDE_PLUGIN_ROOT}、发现机制、组织方式）
- 集成模式（agent、技能、钩子协调）
- 验证模式（输入、文件、资源验证、错误处理）

**待完成的增强（进行中）：**
- 高级工作流（多步骤命令序列）
- 测试策略（如何有效测试命令）
- 文档模式（命令文档最佳实践）
- 市场注意事项（发布与分发）

## 维护

更新此技能时：
1. 保持 SKILL.md 专注于核心基础知识
2. 将详细规范移至 references/
3. 在 examples/ 中添加不同使用场景的示例
4. 新增字段时更新 frontmatter
5. 全文保持祈使句/不定式形式
6. 确保示例适用于当前版本的 Claude Code

## 版本历史

**v0.1.0**（2025-01-15）：
- 初始版本，包含基础命令知识
- Frontmatter 字段参考
- 10 个简单命令示例
- 可扩展插件专属模式
