# Claude Code 配置插件

分析代码库并推荐量身定制的 Claude Code 自动化方案——钩子、技能、MCP 服务器等。

## 功能说明

Claude 使用此技能扫描你的代码库，并在每个类别中推荐 1-2 个最优自动化方案：

- **MCP 服务器** - 外部集成（context7 用于文档查询，Playwright 用于前端测试）
- **技能** - 打包的专业能力（Plan Agent、前端设计）
- **钩子** - 自动触发操作（自动格式化、自动检查、屏蔽敏感文件）
- **子 Agent** - 专项审查（安全、性能、无障碍访问）
- **斜杠命令** - 快捷工作流（/test、/pr-review、/explain）

此技能**只读** - 仅分析，不修改文件。

## 用法

```
"为这个项目推荐自动化方案"
"帮我配置 Claude Code"
"我应该使用哪些钩子？"
```

<img src="automation-recommender-example.png" alt="自动化推荐器分析代码库并提供量身定制的建议" width="600">

## 作者

Isabella He (isabella@anthropic.com)
