---
allowed-tools: Bash(git add:*), Bash(git status:*), Bash(git commit:*)
description: 创建 git 提交
---

## 上下文

- 当前 git 状态：!`git status`
- 当前 git 差异（暂存和未暂存的改动）：!`git diff HEAD`
- 当前分支：!`git branch --show-current`
- 近期提交记录：!`git log --oneline -10`

## 你的任务

根据以上改动，创建单次 git 提交。

你可以在单次响应中调用多个工具。请在单条消息中完成暂存和提交操作。不要使用其他工具或执行其他操作。除这些工具调用外，不要发送任何其他文字或消息。
