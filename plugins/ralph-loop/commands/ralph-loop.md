---
description: "在当前会话中启动 Ralph 循环"
argument-hint: "提示词 [--max-iterations N] [--completion-promise 文本]"
allowed-tools: ["Bash(${CLAUDE_PLUGIN_ROOT}/scripts/setup-ralph-loop.sh:*)"]
hide-from-slash-command-tool: "true"
---

# Ralph Loop 命令

执行设置脚本以初始化 Ralph 循环：

```!
"${CLAUDE_PLUGIN_ROOT}/scripts/setup-ralph-loop.sh" $ARGUMENTS
```

请处理该任务。当你尝试退出时，Ralph 循环将把相同的提示词再次送入，开始下一次迭代。你可以在文件和 git 历史中看到之前的工作成果，从而持续迭代改进。

重要规则：如果设置了完成承诺，只有当该声明完全、无可置疑地为真时，你才能输出它。不要为了退出循环而输出虚假承诺，即使你认为自己陷入僵局或应该因其他原因退出。该循环的设计目的是持续运行，直到真正完成为止。
