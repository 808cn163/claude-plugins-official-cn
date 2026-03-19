# CLAUDE.md 管理插件

用于维护和改进 CLAUDE.md 文件的工具——审计质量、捕获会话学习成果，并保持项目记忆的时效性。

## 功能说明

两个互补的工具，各有不同用途：

| | claude-md-improver（技能） | /revise-claude-md（命令） |
|---|---|---|
| **用途** | 使 CLAUDE.md 与代码库保持同步 | 捕获会话学习成果 |
| **触发条件** | 代码库发生变更 | 会话结束时 |
| **使用时机** | 定期维护 | 会话揭示了缺失的上下文 |

## 使用方法

### 技能：claude-md-improver

将 CLAUDE.md 文件与当前代码库状态进行审计对比：

```
"审计我的 CLAUDE.md 文件"
"检查我的 CLAUDE.md 是否是最新的"
```

<img src="claude-md-improver-example.png" alt="CLAUDE.md 改进工具，显示质量评分和推荐更新" width="600">

### 命令：/revise-claude-md

捕获当前会话的学习成果：

```
/revise-claude-md
```

<img src="revise-claude-md-example.png" alt="revise 命令将会话学习成果写入 CLAUDE.md" width="600">

## 作者

Isabella He (isabella@anthropic.com)
