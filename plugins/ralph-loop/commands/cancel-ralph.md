---
description: "取消活跃的 Ralph 循环"
allowed-tools: ["Bash(test -f .claude/ralph-loop.local.md:*)", "Bash(rm .claude/ralph-loop.local.md)", "Read(.claude/ralph-loop.local.md)"]
hide-from-slash-command-tool: "true"
---

# 取消 Ralph

取消 Ralph 循环的步骤：

1. 使用 Bash 检查 `.claude/ralph-loop.local.md` 是否存在：`test -f .claude/ralph-loop.local.md && echo "EXISTS" || echo "NOT_FOUND"`

2. **如果未找到（NOT_FOUND）**：提示 "未找到活跃的 Ralph 循环。"

3. **如果存在（EXISTS）**：
   - 读取 `.claude/ralph-loop.local.md`，从 `iteration:` 字段获取当前迭代次数
   - 使用 Bash 删除该文件：`rm .claude/ralph-loop.local.md`
   - 报告："已取消 Ralph 循环（当前处于第 N 次迭代）"，其中 N 为迭代值
