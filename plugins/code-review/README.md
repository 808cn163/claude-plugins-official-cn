# 代码审查插件

使用多个专业 Agent 并结合基于置信度的评分机制，对 Pull Request 进行自动化代码审查，有效过滤误报。

## 概述

代码审查插件通过并行启动多个 Agent，从不同角度独立审查改动，实现 Pull Request 审查的自动化。它利用置信度评分过滤误报，确保只发布高质量、可操作的反馈意见。

## 命令

### `/code-review`

使用多个专业 Agent 对 Pull Request 执行自动化代码审查。

**执行流程：**
1. 检查是否需要审查（跳过已关闭、草稿、琐碎或已审查的 PR）
2. 从仓库中收集相关的 CLAUDE.md 规范文件
3. 汇总 Pull Request 的改动内容
4. 并行启动 4 个独立 Agent 进行审查：
   - **Agent #1 和 #2**：审查是否符合 CLAUDE.md 规范
   - **Agent #3**：扫描改动中的明显错误
   - **Agent #4**：通过 git blame/历史记录分析上下文相关问题
5. 对每个问题按 0-100 评定置信度分数
6. 过滤掉置信度低于 80 的问题
7. 仅发布高置信度问题的审查评论

**用法：**
```bash
/code-review
```

**示例工作流：**
```bash
# 在 PR 分支上运行：
/code-review

# Claude 将会：
# - 并行启动 4 个审查 Agent
# - 对每个问题评定置信度分数
# - 发布置信度 ≥80 的问题评论
# - 若无高置信度问题则不发布评论
```

**功能特性：**
- 多个独立 Agent 确保审查全面性
- 基于置信度的评分减少误报（阈值：80）
- 显式验证规范条目的 CLAUDE.md 合规性检查
- 漏洞检测聚焦于改动内容（而非已有问题）
- 通过 git blame 进行历史上下文分析
- 自动跳过已关闭、草稿或已审查的 PR
- 直接链接到代码，包含完整 SHA 和行号范围

**审查评论格式：**
```markdown
## Code review

Found 3 issues:

1. Missing error handling for OAuth callback (CLAUDE.md says "Always handle OAuth errors")

https://github.com/owner/repo/blob/abc123.../src/auth.ts#L67-L72

2. Memory leak: OAuth state not cleaned up (bug due to missing cleanup in finally block)

https://github.com/owner/repo/blob/abc123.../src/auth.ts#L88-L95

3. Inconsistent naming pattern (src/conventions/CLAUDE.md says "Use camelCase for functions")

https://github.com/owner/repo/blob/abc123.../src/utils.ts#L23-L28
```

**置信度评分说明：**
- **0**：完全不确定，属于误报
- **25**：有一定把握，可能是真实问题
- **50**：中等把握，问题真实但影响较小
- **75**：高度确信，问题真实且重要
- **100**：绝对确定，问题确实存在

**被过滤的误报类型：**
- PR 中未引入的已有问题
- 看似漏洞但实际上不是的代码
- 吹毛求疵的细节问题
- 静态检查工具会捕获的问题
- 通用代码质量问题（除非在 CLAUDE.md 中有明确要求）
- 带有 lint ignore 注释的问题

## 安装

此插件已包含在 Claude Code 仓库中，使用 Claude Code 时命令自动可用。

## 最佳实践

### 使用 `/code-review`
- 维护清晰的 CLAUDE.md 文件以获得更好的合规性检查
- 信任 80+ 置信度阈值——误报已被过滤
- 对所有非琐碎的 Pull Request 运行审查
- 将 Agent 的发现作为人工审查的起点
- 根据重复出现的审查模式更新 CLAUDE.md

### 适用场景
- 所有包含实质性改动的 Pull Request
- 涉及关键代码路径的 PR
- 多人协作的 PR
- 需要验证规范合规性的 PR

### 不适用场景
- 已关闭或草稿 PR（会自动跳过）
- 琐碎的自动化 PR（会自动跳过）
- 需要立即合并的紧急热修复
- 已审查过的 PR（会自动跳过）

## 工作流集成

### 标准 PR 审查流程：
```bash
# 提交包含改动的 PR
/code-review

# 查看自动化反馈
# 进行必要的修复
# 准备好后合并
```

### 集成到 CI/CD：
```bash
# 在 PR 创建或更新时触发
# 自动发布审查评论
# 若已存在审查则跳过
```

## 环境要求

- 集成了 GitHub 的 Git 仓库
- 已安装并完成身份验证的 GitHub CLI（`gh`）
- CLAUDE.md 文件（可选，但建议配置以支持规范检查）

## 故障排查

### 审查耗时过长

**现象**：大型 PR 上 Agent 运行缓慢

**解决方案**：
- 大量改动时耗时较长属正常情况——Agent 并行运行
- 4 个独立 Agent 确保审查的全面性
- 建议将大型 PR 拆分为多个小 PR

### 误报过多

**现象**：审查标记了并非真实问题的内容

**解决方案**：
- 默认阈值为 80（已过滤大多数误报）
- 在 CLAUDE.md 中更明确地说明关注重点
- 考虑被标记的问题是否确实有效

### 没有发布审查评论

**现象**：`/code-review` 运行完毕但未出现评论

**解决方案**：
检查以下情况：
- PR 已关闭（跳过审查）
- PR 是草稿（跳过审查）
- PR 属于琐碎/自动化类型（跳过审查）
- PR 已有审查记录（跳过审查）
- 没有问题达到 ≥80 置信度（无需发布评论）

### 链接格式错误

**现象**：代码链接在 GitHub 中无法正确渲染

**解决方案**：
链接必须严格遵循以下格式：
```
https://github.com/owner/repo/blob/[完整sha]/path/file.ext#L[起始行]-L[结束行]
```
- 必须使用完整 SHA（不可缩写）
- 必须使用 `#L` 标注方式
- 必须包含至少 1 行上下文的行号范围

### GitHub CLI 无法使用

**现象**：`gh` 命令执行失败

**解决方案**：
- 安装 GitHub CLI：`brew install gh`（macOS）或参见 [GitHub CLI 安装说明](https://cli.github.com/)
- 身份验证：`gh auth login`
- 确认仓库已配置 GitHub 远端

## 使用技巧

- **编写具体的 CLAUDE.md 文件**：规范越清晰，审查质量越高
- **PR 中包含足够上下文**：有助于 Agent 理解改动意图
- **善用置信度评分**：≥80 的问题通常是准确的
- **迭代优化规范**：根据重复出现的模式更新 CLAUDE.md
- **自动化审查**：将其配置为 PR 工作流的一部分
- **信任过滤机制**：阈值设计用于减少噪音

## 配置说明

### 调整置信度阈值

默认阈值为 80。如需调整，请修改命令文件 `commands/code-review.md`：
```markdown
Filter out any issues with a score less than 80.
```

将 `80` 替换为你期望的阈值（0-100）。

### 自定义审查重点

编辑 `commands/code-review.md` 以添加或修改 Agent 任务：
- 添加安全专项 Agent
- 添加性能分析 Agent
- 添加无障碍检查 Agent
- 添加文档质量检查

## 技术细节

### Agent 架构
- **2 个 CLAUDE.md 合规性 Agent**：规范检查的冗余保障
- **1 个漏洞检测器**：专注于改动中的明显错误
- **1 个历史分析器**：基于 git blame 和历史记录的上下文分析
- **N 个置信度评分器**：每个问题对应一个独立评分 Agent

### 评分系统
- 每个问题独立评定 0-100 分
- 评分综合考虑证据强度和验证结果
- 阈值（默认 80）过滤低置信度问题
- 对于 CLAUDE.md 相关问题：验证规范是否明确提及该问题

### GitHub 集成
使用 `gh` CLI 实现：
- 查看 PR 详情和差异
- 获取仓库数据
- 读取 git blame 和历史记录
- 发布审查评论

## 作者

Boris Cherny (boris@anthropic.com)

## 版本

1.0.0
