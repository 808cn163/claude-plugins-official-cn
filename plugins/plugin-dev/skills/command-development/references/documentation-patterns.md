# 命令文档模式

创建自文档化、可维护命令的策略，提供卓越的用户体验。

## 概述

文档完善的命令更易于使用、维护和分发。文档应嵌入命令本身，让用户和维护者能够即时访问。

## 自文档化命令结构

### 完整命令模板

```markdown
---
description: 清晰、可操作的描述，60 字符以内
argument-hint: [arg1] [arg2] [optional-arg]
allowed-tools: Read, Bash(git:*)
model: sonnet
---

<!--
COMMAND: command-name
VERSION: 1.0.0
AUTHOR: Team Name
LAST UPDATED: 2025-01-15

PURPOSE:
详细说明此命令的功能及其存在的原因。

USAGE:
  /command-name arg1 arg2

ARGUMENTS:
  arg1: 第一个参数的描述（必填）
  arg2: 第二个参数的描述（可选，默认为 X）

EXAMPLES:
  /command-name feature-branch main
    → 将 feature-branch 与 main 进行对比

  /command-name my-branch
    → 将 my-branch 与当前分支对比

REQUIREMENTS:
  - Git 仓库
  - 分支必须存在
  - 有读取仓库的权限

RELATED COMMANDS:
  /other-command - 相关功能
  /another-command - 替代方法

TROUBLESHOOTING:
  - 如果找不到分支：检查分支名称拼写
  - 如果权限被拒绝：检查仓库访问权限

CHANGELOG:
  v1.0.0 (2025-01-15): 初始版本
  v0.9.0 (2025-01-10): 测试版本
-->

# 命令实现

[命令提示内容在此……]

[说明将发生什么……]

[引导用户完成步骤……]

[提供清晰的输出……]
```

### 文档注释章节

**PURPOSE**：命令存在的原因
- 解决的问题
- 使用场景
- 何时使用 vs