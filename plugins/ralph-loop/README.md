# Ralph Loop 插件

在 Claude Code 中实现 Ralph Wiggum 技术，用于迭代式自引用 AI 开发循环。

## 什么是 Ralph Loop？

Ralph Loop 是一种基于持续 AI 代理循环的开发方法论。正如 Geoffrey Huntley 所描述的：**「Ralph 就是一个 Bash 循环」** — 一个简单的 `while true`，反复向 AI 代理输入一个提示文件，使其能够迭代改进工作直至完成。

这一技术灵感来源于 Ralph Wiggum 编程技术（以《辛普森一家》中的角色命名），体现了在挫折中坚持迭代的哲学。

### 核心概念

本插件通过**停止钩子（Stop hook）**拦截 Claude 的退出尝试来实现 Ralph：

```bash
# 您只需运行一次：
/ralph-loop "您的任务描述" --completion-promise "DONE"

# 然后 Claude Code 自动：
# 1. 执行任务
# 2. 尝试退出
# 3. 停止钩子阻止退出
# 4. 停止钩子将相同提示再次输入
# 5. 重复直到完成
```

循环发生在**当前会话内部** — 无需外部 bash 循环。`hooks/stop-hook.sh` 中的停止钩子通过阻止正常会话退出来创建自引用反馈循环。

这创建了一个**自引用反馈循环**，其中：
- 迭代之间提示词保持不变
- Claude 之前的工作持久保存在文件中
- 每次迭代都能看到修改后的文件和 git 历史
- Claude 通过读取文件中自己过去的工作来自主改进

## 快速开始

```bash
/ralph-loop "构建一个待办事项 REST API。要求：CRUD 操作、输入验证、测试。完成后输出 <promise>COMPLETE</promise>。" --completion-promise "COMPLETE" --max-iterations 50
```

Claude 将：
- 迭代实现 API
- 运行测试并查看失败情况
- 根据测试输出修复 Bug
- 迭代直到满足所有要求
- 完成后输出完成承诺语

## 命令

### /ralph-loop

在当前会话中启动 Ralph 循环。

**用法：**
```bash
/ralph-loop "<提示词>" --max-iterations <n> --completion-promise "<文本>"
```

**选项：**
- `--max-iterations <n>` — 在 N 次迭代后停止（默认：无限制）
- `--completion-promise <文本>` — 表示完成的短语

### /cancel-ralph

取消当前活跃的 Ralph 循环。

**用法：**
```bash
/cancel-ralph
```

## 提示词编写最佳实践

### 1. 明确的完成标准

❌ 不好：「构建一个待办事项 API，把它做好。」

✅ 好的写法：
```markdown
构建一个待办事项 REST API。

完成标准：
- 所有 CRUD 端点正常工作
- 输入验证就位
- 测试通过（覆盖率 > 80%）
- 包含 API 文档的 README
- 输出：<promise>COMPLETE</promise>
```

### 2. 递增式目标

❌ 不好：「创建一个完整的电商平台。」

✅ 好的写法：
```markdown
第一阶段：用户认证（JWT、测试）
第二阶段：商品目录（列表/搜索、测试）
第三阶段：购物车（添加/删除、测试）

所有阶段完成后输出 <promise>COMPLETE</promise>。
```

### 3. 自我纠错

❌ 不好：「为功能 X 编写代码。」

✅ 好的写法：
```markdown
按照 TDD 实现功能 X：
1. 编写失败的测试
2. 实现功能
3. 运行测试
4. 如果有失败，调试并修复
5. 如需要则重构
6. 重复直到全部通过
7. 输出：<promise>COMPLETE</promise>
```

### 4. 逃生出口

始终使用 `--max-iterations` 作为安全网，防止在不可能完成的任务上陷入无限循环：

```bash
# 推荐：始终设置合理的迭代次数限制
/ralph-loop "尝试实现功能 X" --max-iterations 20

# 在提示词中包含卡住时的处理方式：
# "经过 15 次迭代后，如果仍未完成：
#  - 记录阻碍进展的因素
#  - 列出已尝试的方法
#  - 建议替代方案"
```

**注意**：`--completion-promise` 使用精确字符串匹配，因此无法用于多个完成条件（如「SUCCESS」vs「BLOCKED」）。请始终依赖 `--max-iterations` 作为主要安全机制。

## 设计理念

Ralph 体现了几项关键原则：

### 1. 迭代优于完美
不要追求一次性做好。让循环来精炼工作成果。

### 2. 失败即数据
「确定性失败」意味着失败是可预测且有参考价值的。利用它们来调优提示词。

### 3. 操作技巧至关重要
成功取决于编写好的提示词，而非仅仅依赖好的模型。

### 4. 坚持才能胜利
持续尝试直到成功。循环自动处理重试逻辑。

## 何时使用 Ralph

**适合的场景：**
- 有明确成功标准的定义明确的任务
- 需要迭代和精化的任务（如让测试通过）
- 可以放手不管的全新项目
- 可自动验证的任务（测试、代码检查工具）

**不适合的场景：**
- 需要人工判断或设计决策的任务
- 一次性操作
- 成功标准不明确的任务
- 生产环境调试（改用针对性调试）

## 真实案例结果

- 在 Y Combinator 黑客马拉松测试中，一夜成功生成 6 个代码仓库
- 以 297 美元的 API 成本完成了一份价值 5 万美元的合同
- 使用此方法历时 3 个月创建了完整的编程语言（「cursed」）

## Windows 兼容性

停止钩子使用的 bash 脚本需要 Git for Windows 才能正常运行。

**问题**：在 Windows 上，`bash` 命令可能解析为 WSL bash（通常配置有误）而非 Git Bash，导致钩子失败并出现如下错误：
- `wsl: Unknown key 'automount.crossDistro'`
- `execvpe(/bin/bash) failed: No such file or directory`

**解决方法**：编辑缓存插件的 `hooks/hooks.json`，明确使用 Git Bash：

```json
"command": "\"C:/Program Files/Git/bin/bash.exe\" ${CLAUDE_PLUGIN_ROOT}/hooks/stop-hook.sh"
```

**路径**：`~/.claude/plugins/cache/claude-plugins-official/ralph-wiggum/<hash>/hooks/hooks.json`

**注意**：使用 `Git/bin/bash.exe`（PATH 正确配置的包装器），而非 `Git/usr/bin/bash.exe`（PATH 中没有工具的原始 MinGW bash）。

## 了解更多

- 原始技术：https://ghuntley.com/ralph/
- Ralph 编排器：https://github.com/mikeyobrien/ralph-orchestrator

## 获取帮助

在 Claude Code 中运行 `/help` 获取详细的命令参考和示例。
