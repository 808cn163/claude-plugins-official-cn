---
name: example-command
description: 一个展示 frontmatter 选项和 skills/<name>/SKILL.md 布局的示例用户调用型技能
argument-hint: <required-arg> [optional-arg]
allowed-tools: [Read, Glob, Grep, Bash]
---

# 示例命令（技能格式）

本文件演示用于用户调用型斜杠命令的 `skills/<name>/SKILL.md` 布局。它与旧版 `commands/example-command.md` 格式在功能上完全相同——两者加载方式一致，唯一的区别是文件布局。

## 参数

用户调用此技能时传入的参数：$ARGUMENTS

## 使用说明

当此技能被调用时：

1. 解析用户提供的参数
2. 使用允许的工具执行请求的操作
3. 将结果反馈给用户

## Frontmatter 选项参考

此布局的技能支持以下 frontmatter 字段：

- **name**：技能标识符（与目录名一致）
- **description**：在 /help 中显示的简短描述
- **argument-hint**：向用户展示的命令参数提示
- **allowed-tools**：该技能预授权的工具列表（减少权限提示）
- **model**：覆盖默认模型（例如 "haiku"、"sonnet"、"opus"）

## 使用示例

```
/example-command my-argument
/example-command arg1 arg2
```
