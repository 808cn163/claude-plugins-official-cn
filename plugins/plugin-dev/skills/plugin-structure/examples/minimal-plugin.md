# 最简插件示例

一个只含单个命令的最基础插件。

## 目录结构

```
hello-world/
├── .claude-plugin/
│   └── plugin.json
└── commands/
    └── hello.md
```

## 文件内容

### .claude-plugin/plugin.json

```json
{
  "name": "hello-world"
}
```

### commands/hello.md

```markdown
---
name: hello
description: 输出一条友好的问候消息
---

# Hello 命令

向用户输出一条友好的问候。

## 实现

向用户输出以下消息：

> 你好！这是来自 hello-world 插件的简单命令。
>
> 以此为起点，构建更复杂的插件吧。

在问候语中包含当前时间戳，以表明命令已成功执行。
```

## 使用方式

安装插件后：

```
$ claude
> /hello
你好！这是来自 hello-world 插件的简单命令。

以此为起点，构建更复杂的插件吧。

执行时间：2025-01-15 14:30:22 UTC
```

## 关键点

1. **最小化清单**：仅包含必需的 `name` 字段
2. **单个命令**：`commands/` 目录下只有一个 markdown 文件
3. **自动发现**：Claude Code 自动找到该命令
4. **无依赖**：不需要脚本、hooks 或外部资源

## 适用场景

- 快速原型验证
- 单一用途的工具
- 学习插件开发
- 具有特定功能的团队内部工具

## 扩展此插件

若要添加更多功能：

1. **添加命令**：在 `commands/` 中创建更多 `.md` 文件
2. **添加元数据**：在 `plugin.json` 中添加版本、描述、作者信息
3. **添加代理**：创建 `agents/` 目录并添加代理定义
4. **添加 hooks**：创建 `hooks/hooks.json` 用于事件处理
