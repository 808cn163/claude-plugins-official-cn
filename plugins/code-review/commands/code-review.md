---
allowed-tools: Bash(gh issue view:*), Bash(gh search:*), Bash(gh issue list:*), Bash(gh pr comment:*), Bash(gh pr diff:*), Bash(gh pr view:*), Bash(gh pr list:*)
description: 对 Pull Request 进行代码审查
disable-model-invocation: false
---

对指定的 Pull Request 提供代码审查。

请严格按照以下步骤执行：

1. 使用 Haiku Agent 检查该 Pull Request 是否（a）已关闭，（b）是草稿，（c）不需要代码审查（例如属于自动化 PR，或内容极简且明显无误），或（d）之前已由你完成过审查。若满足任一条件，则不继续执行。
2. 使用另一个 Haiku Agent 获取代码库中所有相关 CLAUDE.md 文件的路径列表（不含文件内容）：包括根目录的 CLAUDE.md（如存在），以及 PR 所修改文件所在目录中的 CLAUDE.md 文件。
3. 使用 Haiku Agent 查看该 Pull Request，并让 Agent 返回改动的摘要。
4. 然后，并行启动 5 个 Sonnet Agent 对改动进行独立代码审查。各 Agent 的任务如下，完成后返回问题列表及每个问题被标记的原因（例如：违反 CLAUDE.md、存在漏洞、历史 git 上下文等）：
   a. Agent #1：审查改动是否符合 CLAUDE.md 规范。注意 CLAUDE.md 是指导 Claude 编写代码的规范，并非所有条目都适用于代码审查阶段。
   b. Agent #2：读取 PR 中的文件改动，对明显漏洞进行浅层扫描。避免读取改动以外的额外上下文，专注于改动本身。关注重大漏洞，忽略细节问题和吹毛求疵的内容，忽略很可能是误报的问题。
   c. Agent #3：读取被修改代码的 git blame 和历史记录，结合历史上下文识别潜在漏洞。
   d. Agent #4：读取曾修改过这些文件的历史 Pull Request，检查这些 PR 上的评论是否也适用于当前 PR。
   e. Agent #5：读取被修改文件中的代码注释，确认 PR 中的改动符合注释中的相关指导要求。
5. 针对第 4 步中发现的每个问题，并行启动一个 Haiku Agent，输入 PR 信息、问题描述以及第 2 步中的 CLAUDE.md 文件列表，由该 Agent 返回一个分数，表示对该问题是真实问题还是误报的置信度。Agent 应在 0-100 的范围内对每个问题评分。对于因 CLAUDE.md 条目而被标记的问题，Agent 需再次确认该 CLAUDE.md 是否确实明确提及了该问题。评分标准如下（请将此标准原文传递给 Agent）：
   a. 0：完全不确定。这是一个误报，经不起简单推敲，或属于已有问题。
   b. 25：有一定把握。这可能是真实问题，但也可能是误报，Agent 无法验证其真实性。若为风格问题，则该问题未在相关 CLAUDE.md 中明确指出。
   c. 50：中等把握。Agent 能够验证这是真实问题，但可能属于吹毛求疵，或在实践中不常发生。相对于 PR 整体而言，重要性不高。
   d. 75：高度确信。Agent 已复核该问题，确认在实践中极有可能触发，PR 中的现有做法不够充分。该问题非常重要，将直接影响代码功能，或是在相关 CLAUDE.md 中被直接提及的问题。
   e. 100：绝对确定。Agent 已复核并确认这是真实问题，且在实践中将频繁出现，有直接证据支撑。
6. 过滤掉所有分数低于 80 的问题。若没有符合条件的问题，则不继续执行。
7. 使用 Haiku Agent 重复第 1 步的资格检查，确认该 PR 仍符合代码审查条件。
8. 最后，使用 gh bash 命令将审查结果评论回 Pull Request。撰写评论时请注意：
   a. 保持输出简洁
   b. 避免使用 emoji
   c. 引用并链接相关代码、文件和 URL

第 4 步和第 5 步中误报的示例：

- 已有问题（非本次 PR 引入）
- 看似漏洞但实际上不是的代码
- 资深工程师不会指出的吹毛求疵问题
- 静态检查工具、类型检查器或编译器会捕获的问题（例如缺失或错误的导入、类型错误、测试失败、格式问题、换行等细枝末节的风格问题）。无需自行运行这些构建步骤——可以安全地假设它们会在 CI 中单独运行。
- 通用代码质量问题（例如缺少测试覆盖、通用安全问题、文档不足），除非 CLAUDE.md 中有明确要求
- CLAUDE.md 中提到的问题，但在代码中已被显式忽略（例如通过 lint ignore 注释）
- 功能上的变更，可能是有意为之或与更大范围的改动直接相关
- 真实存在的问题，但位于用户在 PR 中未修改的代码行上

注意事项：

- 不要检查构建信号，也不要尝试构建或类型检查应用。这些步骤将单独运行，与代码审查无关。
- 使用 `gh` 与 GitHub 交互（例如获取 PR 信息或创建行内评论），而非 web fetch。
- 先制定待办事项列表。
- 每个问题都必须引用并链接（例如引用 CLAUDE.md 时必须附上链接）。
- 最终评论请严格遵循以下格式（以下示例假设发现了 3 个问题）：

---

### Code review

Found 3 issues:

1. <问题简述> (CLAUDE.md says "<...>")

<包含完整 sha1 和行号范围的文件链接，注意必须提供完整 SHA，不可在此使用 bash，例如 https://github.com/anthropics/claude-code/blob/1d54823877c4de72b2316a64032a54afc404e619/README.md#L13-L17>

2. <问题简述> (some/other/CLAUDE.md says "<...>")

<包含完整 sha1 和行号范围的文件链接>

3. <问题简述> (bug due to <文件及代码片段>)

<包含完整 sha1 和行号范围的文件链接>

🤖 Generated with [Claude Code](https://claude.ai/code)

<sub>- If this code review was useful, please react with 👍. Otherwise, react with 👎.</sub>

---

- 若未发现任何问题，则使用以下格式：

---

### Code review

No issues found. Checked for bugs and CLAUDE.md compliance.

🤖 Generated with [Claude Code](https://claude.ai/code)

- 链接到代码时，请严格遵循以下格式，否则 Markdown 预览将无法正确渲染：https://github.com/anthropics/claude-cli-internal/blob/c21d3c10bc8e898b7ac1a2d745bdc9bc4e423afe/package.json#L10-L15
  - 需要完整的 git SHA
  - 必须提供完整 SHA。类似 `https://github.com/owner/repo/blob/$(git rev-parse HEAD)/foo/bar` 的命令将无法使用，因为评论内容会直接以 Markdown 渲染。
  - 仓库名必须与正在审查的仓库一致
  - 文件名后使用 # 符号
  - 行号范围格式为 L[起始行]-L[结束行]
  - 在所评论行的前后各提供至少 1 行上下文（例如评论第 5-6 行时，应链接到 `L4-7`）
