---
description: "解释 Ralph Loop 插件及其可用命令"
---

# Ralph Loop 插件帮助

请向用户说明以下内容：

## 什么是 Ralph Loop？

Ralph Loop 实现了 Ralph Wiggum 技术——一种基于持续 AI 循环的迭代开发方法论，由 Geoffrey Huntley 首创。

**核心概念：**
```bash
while :; do
  cat PROMPT.md | claude-code --continue
done
```

同一个提示词被反复发送给 Claude。"自引用"特性来自 Claude 在文件和 git 历史中看到自己之前的工作成果，而非将输出反馈为输入。

**每次迭代：**
1. Claude 接收相同的提示词
2. 处理任务，修改文件
3. 尝试退出
4. 停止钩子介入，再次送入相同提示词
5. Claude 在文件中看到之前的工作
6. 持续迭代改进，直至完成

该技术被描述为"在不确定的世界中确定性地失败"——失败是可预期的，从而可通过调整提示词进行系统性改进。

## 可用命令

### /ralph-loop <提示词> [选项]

在当前会话中启动 Ralph 循环。

**用法：**
```
/ralph-loop "重构缓存层" --max-iterations 20
/ralph-loop "添加测试" --completion-promise "测试完成"
```

**选项：**
- `--max-iterations <n>` - 自动停止前的最大迭代次数
- `--completion-promise <文本>` - 用于标志完成的承诺短语

**工作原理：**
1. 创建 `.claude/.ralph-loop.local.md` 状态文件
2. 你处理任务
3. 当你尝试退出时，停止钩子介入
4. 再次送入相同提示词
5. 你看到之前的工作成果
6. 持续运行直到检测到承诺或达到最大迭代次数

---

### /cancel-ralph

取消活跃的 Ralph 循环（删除循环状态文件）。

**用法：**
```
/cancel-ralph
```

**工作原理：**
- 检查活跃的循环状态文件
- 删除 `.claude/.ralph-loop.local.md`
- 报告取消结果及当前迭代次数

---

## 关键概念

### 完成承诺

要标志完成，Claude 必须输出 `<promise>` 标签：

```
<promise>任务完成</promise>
```

停止钩子会检测此特定标签。若未设置（或未设置 `--max-iterations`），Ralph 将无限运行。

### 自引用机制

"循环" 并不意味着 Claude 与自身对话，而是：
- 相同的提示词被重复使用
- Claude 的工作成果保存在文件中
- 每次迭代都能看到之前的尝试
- 逐步向目标积累推进

## 示例

### 交互式 Bug 修复

```
/ralph-loop "修复 auth.ts 中的 token 刷新逻辑。所有测试通过后输出 <promise>已修复</promise>。" --completion-promise "已修复" --max-iterations 10
```

你会看到 Ralph：
- 尝试修复
- 运行测试
- 看到失败
- 迭代解决方案
- 在当前会话中进行

## 适用场景

**适合：**
- 有明确成功标准的任务
- 需要迭代和改进的任务
- 带自我纠错的迭代开发
- 全新项目

**不适合：**
- 需要人工判断或设计决策的任务
- 一次性操作
- 成功标准不明确的任务
- 调试生产问题（请改用有针对性的调试方式）

## 了解更多

- 原始技术：https://ghuntley.com/ralph/
- Ralph 协调器：https://github.com/mikeyobrien/ralph-orchestrator
