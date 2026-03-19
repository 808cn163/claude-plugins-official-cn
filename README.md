# Claude Code 插件目录

精心策划的 Claude Code 高质量插件目录。

> **⚠️ 重要提示：** 请确保在安装、更新或使用插件前充分信任该插件。Anthropic 不控制插件所包含的 MCP 服务器、文件或其他软件，也无法验证其是否能按预期工作或是否会发生变更。请访问各插件主页了解更多详情。

## 目录结构

- **`/plugins`** - 由 Anthropic 开发和维护的内部插件
- **`/external_plugins`** - 来自合作伙伴和社区的第三方插件

## 安装方式

插件可通过 Claude Code 的插件系统直接从本市场安装。

运行 `/plugin install {插件名称}@claude-plugins-official` 进行安装

或在 `/plugin > Discover` 中浏览插件

## 贡献指南

### 内部插件

内部插件由 Anthropic 团队成员开发。参考实现请见 `/plugins/example-plugin`。

### 外部插件

第三方合作伙伴可提交插件申请加入市场。外部插件须满足质量与安全标准方可获批。如需提交新插件，请使用[插件目录提交表单](https://clau.de/plugin-directory-submission)。

## 插件结构

每个插件遵循统一的标准结构：

```
plugin-name/
├── .claude-plugin/
│   └── plugin.json      # 插件元数据（必填）
├── .mcp.json            # MCP 服务器配置（可选）
├── commands/            # 斜杠命令（可选）
├── agents/              # Agent 定义（可选）
├── skills/              # 技能定义（可选）
└── README.md            # 文档说明
```

## 许可证

请查阅各链接插件的相关 LICENSE 文件。

## 文档

如需了解更多 Claude Code 插件开发信息，请参阅[官方文档](https://code.claude.com/docs/en/plugins)。
