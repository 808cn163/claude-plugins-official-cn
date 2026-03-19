---
allowed-tools: Bash(git checkout --branch:*), Bash(git add:*), Bash(git status:*), Bash(git push:*), Bash(git commit:*), Bash(gh pr create:*)
description: 提交、推送并创建 PR
---

## 上下文

- 当前 git 状态：!`git status`
- 当前 git 差异（暂存和未暂存的改动）：!`git diff HEAD`
- 当前分支：!`git branch --show-current`

## 你的任务

根据以上改动：

1. 若当前在 main 分支上，则创建新分支
2. 使用合适的提交信息创建单次提交
3. 将分支推送到 origin
4. 使用 `gh pr create` 创建 Pull Request
5. 你可以在单次响应中调用多个工具。你必须在单条消息中完成以上所有操作。不要使用其他工具或执行其他操作。除这些工具调用外，不要发送任何其他文字或消息。
