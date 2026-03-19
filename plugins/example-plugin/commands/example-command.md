---
description: 一个展示命令 frontmatter 选项的示例斜杠命令（旧版格式）
argument-hint: <required-arg> [optional-arg]
allowed-tools: [Read, Glob, Grep, Bash]
---

# 示例命令（旧版 `commands/` 格式）

> **说明：** 本文件演示旧版 `commands/*.md` 布局。新插件请优先使用 `skills/<name>/SKILL.md` 目录格式（参见本插件中的 `skills/example-command/SKILL.md`）。两者加载方式完全相同——唯一的区别是文件布局。

本命令演示斜杠命令的结构和 frontmatter 选项。

## 参数

用户调用此命令时传入的参数：$ARGUMENTS

## 使用说明

当此命令被调用时：

1. 解析用户提供的参数
2. 使用允许的工具执行请求的操作
3. 将结果反馈给用户

## Frontmatter 选项参考

命令支持以下 frontmatter 字段：

- **description**：在 /help 中显示的简短描述
- **argument-hint**：向用户展示的命令参数提示
- **allowed-tools**：该命令预授权的工具列表（减少权限提示）
- **model**：覆盖默认模型（例如 "haiku"、"sonnet"、"opus"）

## 使用示例

```
/example-command my-argument
/example-command arg1 arg2
```
