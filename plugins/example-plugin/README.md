# 示例插件

一个全面展示 Claude Code 扩展选项的示例插件。

## 目录结构

```
example-plugin/
├── .claude-plugin/
│   └── plugin.json            # 插件元数据
├── .mcp.json                  # MCP 服务器配置
├── skills/
│   ├── example-skill/
│   │   └── SKILL.md           # 模型调用型技能（上下文引导）
│   └── example-command/
│       └── SKILL.md           # 用户调用型技能（斜杠命令）
└── commands/
    └── example-command.md     # 旧版斜杠命令格式（见下方说明）
```

## 扩展选项

### 技能（`skills/`）

技能是模型调用型能力和用户调用型斜杠命令的首选格式。在子目录中创建 `SKILL.md`：

**模型调用型技能**（由任务上下文触发）：

```yaml
---
name: skill-name
description: 触发此技能的条件
version: 1.0.0
---
```

**用户调用型技能**（斜杠命令 — `/skill-name`）：

```yaml
---
name: skill-name
description: 在 /help 中显示的简短描述
argument-hint: <arg1> [optional-arg]
allowed-tools: [Read, Glob, Grep]
---
```

### 命令（`commands/`）— 旧版格式

> **说明：** `commands/*.md` 布局是旧版格式，其加载方式与 `skills/<name>/SKILL.md` 完全相同——唯一的区别是文件布局。新插件请优先使用 `skills/` 目录格式。本插件保留 `commands/example-command.md` 作为旧版布局的参考示例。

### MCP 服务器（`.mcp.json`）

通过模型上下文协议配置外部工具集成：

```json
{
  "server-name": {
    "type": "http",
    "url": "https://mcp.example.com/api"
  }
}
```

## 使用方法

- `/example-command [args]` - 运行示例斜杠命令
- 示例技能根据任务上下文自动激活
- 示例 MCP 根据任务上下文自动激活
