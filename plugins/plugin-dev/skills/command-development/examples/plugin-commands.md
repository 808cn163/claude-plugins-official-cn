# 插件命令示例

为 Claude Code 插件设计的命令实用示例，展示插件专属模式与功能。

## 目录

1. [简单插件命令](#1-简单插件命令)
2. [基于脚本的分析](#2-基于脚本的分析)
3. [基于模板的生成](#3-基于模板的生成)
4. [多脚本工作流](#4-多脚本工作流)
5. [配置驱动的部署](#5-配置驱动的部署)
6. [Agent 集成](#6-agent-集成)
7. [技能集成](#7-技能集成)
8. [多组件工作流](#8-多组件工作流)
9. [带验证的输入命令](#9-带验证的输入命令)
10. [环境感知命令](#10-环境感知命令)

---

## 1. 简单插件命令

**使用场景：** 使用插件脚本的基础命令

**文件：** `commands/analyze.md`

```markdown
---
description: 使用插件工具分析代码质量
argument-hint: [file-path]
allowed-tools: Bash(node:*), Read
---

使用插件的质量检查器分析 @$1：

!`node ${CLAUDE_PLUGIN_ROOT}/scripts/quality-check.js $1`

审查分析输出并提供：
1. 发现摘要
2. 需要优先处理的问题
3. 改进建议
4. 代码质量得分解读
```

**关键特性：**
- 使用 `${CLAUDE_PLUGIN_ROOT}` 实现可移植路径
- 将文件引用与脚本执行相结合
- 简单的单一用途命令

---

## 2. 基于脚本的分析

**使用场景：** 使用多个插件脚本运行全面分析

**文件：** `commands/full-audit.md`

```markdown
---
description: 使用插件套件进行完整代码审计
argument-hint: [directory]
allowed-tools: Bash(*)
model: sonnet
---

对 $1 执行完整审计：

**安全扫描：**
!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/security-scan.sh $1`

**性能分析：**
!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/perf-analyze.sh $1`

**最佳实践检查：**
!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/best-practices.sh $1`

分析所有结果并创建全面报告，包括：
- 需要立即处理的严重问题
- 性能优化机会
- 安全漏洞及修复方案
- 整体健康评分和建议
```

**关键特性：**
- 多脚本执行
- 组织有序的输出章节
- 全面的工作流
- 清晰的报告结构

---

## 3. 基于模板的生成

**使用场景：** 按照插件模板生成文档

**文件：** `commands/gen-api-docs.md`

```markdown
---
description: 从模板生成 API 文档
argument-hint: [api-file]
---

模板结构：@${CLAUDE_PLUGIN_ROOT}/templates/api-documentation.md

API 实现：@$1

按照上方模板格式生成完整的 API 文档。

确保文档包含：
- 带 HTTP 方法的端点描述
- 请求/响应 Schema
- 认证要求
- 错误码与处理
- 带 curl 命令的使用示例
- 限流信息

将输出格式化为适合 README 或文档站点的 Markdown。
```

**关键特性：**
- 使用插件模板
- 将模板与源文件结合
- 标准化输出格式
- 清晰的文档结构

---

## 4. 多脚本工作流

**使用场景：** 编排构建、测试和部署工作流

**文件：** `commands/release.md`

```markdown
---
description: 执行完整的发布工作流
argument-hint: [version]
allowed-tools: Bash(*), Read
---

执行版本 $1 的发布工作流：

**第一步 - 发布前验证：**
!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/pre-release-check.sh $1`

**第二步 - 构建制品：**
!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/build-release.sh $1`

**第三步 - 运行测试套件：**
!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/run-tests.sh`

**第四步 - 打包发布：**
!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/package.sh $1`

审查所有步骤的输出并报告：
1. 任何失败或警告
2. 构建制品位置
3. 测试结果摘要
4. 部署的后续步骤
5. 如有需要的回滚计划
```

**关键特性：**
- 多步骤工作流
- 顺序脚本执行
- 清晰的步骤编号
- 全面的报告

---

## 5. 配置驱动的部署

**使用场景：** 使用环境特定的插件配置进行部署

**文件：** `commands/deploy.md`

```markdown
---
description: 将应用部署到环境
argument-hint: [environment]
allowed-tools: Read, Bash(*)
---

$1 的部署配置：@${CLAUDE_PLUGIN_ROOT}/config/$1-deploy.json

当前 git 状态：!`git rev-parse --short HEAD`

构建信息：!`cat package.json | grep -E '(name|version)'`

使用上方配置将应用部署到 $1 环境。

部署检查清单：
1. 验证配置设置
2. 为 $1 构建应用
3. 运行部署前测试
4. 部署到目标环境
5. 运行冒烟测试
6. 验证部署成功
7. 更新部署日志

报告部署状态及遇到的任何问题。
```

**关键特性：**
- 环境特定配置
- 动态配置文件加载
- 部署前验证
- 结构化检查清单

---

## 6. Agent 集成

**使用场景：** 启动插件 agent 执行复杂任务的命令

**文件：** `commands/deep-review.md`

```markdown
---
description: 使用插件 agent 进行深度代码审查
argument-hint: [file-or-directory]
---

使用 code-reviewer agent 对 @$1 发起全面代码审查。

Agent 将执行：
1. **静态分析** - 检查代码异味和反模式
2. **安全审计** - 识别潜在漏洞
3. **性能审查** - 发现优化机会
4. **最佳实践** - 确保代码遵循标准
5. **文档检查** - 验证文档是否充分

Agent 可访问：
- 插件的 lint 规则：${CLAUDE_PLUGIN_ROOT}/config/lint-rules.json
- 安全检查清单：${CLAUDE_PLUGIN_ROOT}/checklists/security.md
- 性能指南：${CLAUDE_PLUGIN_ROOT}/docs/performance.md

注意：此命令使用 Task 工具启动插件的 code-reviewer agent 进行深度分析。
```

**关键特性：**
- 委托给插件 agent
- 说明 agent 能力
- 引用插件资源
- 明确的范围定义

---

## 7. 技能集成

**使用场景：** 利用插件技能专业知识的命令

**文件：** `commands/document-api.md`

```markdown
---
description: 按照插件标准编写 API 文档
argument-hint: [api-file]
---

API 源代码：@$1

按照插件的 API 文档规范生成 API 文档。

使用 api-documentation-standards 技能确保：
- **OpenAPI 合规** - 遵循 OpenAPI 3.0 规范
- **格式一致** - 使用插件的文档风格
- **覆盖完整** - 为所有端点和 Schema 提供文档
- **示例质量** - 提供真实的使用示例
- **错误文档** - 覆盖所有错误场景

该技能提供：
- 标准文档模板
- API 文档最佳实践
- 此代码库的常用模式
- 质量验证标准

生成可用于生产的 API 文档。
```

**关键特性：**
- 按名称调用插件技能
- 说明技能用途
- 明确的预期
- 利用技能知识

---

## 8. 多组件工作流

**使用场景：** 使用 agent、技能和脚本的复杂工作流

**文件：** `commands/complete-review.md`

```markdown
---
description: 使用所有插件组件进行全面审查
argument-hint: [file-path]
allowed-tools: Bash(node:*), Read
---

目标文件：@$1

执行全面审查工作流：

**第一阶段：自动分析**
运行插件分析器：!`node ${CLAUDE_PLUGIN_ROOT}/scripts/analyze.js $1`

**第二阶段：深度审查（Agent）**
启动 code-quality-reviewer agent 进行详细分析。
Agent 将检查：
- 代码结构与组织
- 错误处理模式
- 测试覆盖率
- 文档质量

**第三阶段：规范检查（技能）**
使用 coding-standards 技能验证：
- 命名规范
- 代码格式
- 最佳实践遵循情况
- 框架特定模式

**第四阶段：报告生成**
模板：@${CLAUDE_PLUGIN_ROOT}/templates/review-report.md

按照模板将所有发现汇编成全面报告。

**第五阶段：建议**
生成优先排序的行动项：
1. 严重问题（必须修复）
2. 重要改进（应该修复）
3. 锦上添花的优化（可以修复）

每项包含具体文件位置和建议的变更。
```

**关键特性：**
- 多阶段工作流
- 结合脚本、agent、技能
- 基于模板的报告
- 优先排序的输出

---

## 9. 带验证的输入命令

**使用场景：** 带输入验证和错误处理的命令

**文件：** `commands/build-env.md`

```markdown
---
description: 为特定环境构建（带验证）
argument-hint: [environment]
allowed-tools: Bash(*)
---

验证环境参数：!`echo "$1" | grep -E "^(dev|staging|prod)$" && echo "VALID" || echo "INVALID"`

检查构建脚本是否存在：!`test -x ${CLAUDE_PLUGIN_ROOT}/scripts/build.sh && echo "EXISTS" || echo "MISSING"`

验证配置是否可用：!`test -f ${CLAUDE_PLUGIN_ROOT}/config/$1.json && echo "FOUND" || echo "NOT_FOUND"`

如果所有验证通过：

**配置：** @${CLAUDE_PLUGIN_ROOT}/config/$1.json

**执行构建：** !`bash ${CLAUDE_PLUGIN_ROOT}/scripts/build.sh $1 2>&1`

**验证结果：** !`bash ${CLAUDE_PLUGIN_ROOT}/scripts/validate-build.sh $1 2>&1`

报告构建状态及任何问题。

如果验证失败：
- 说明哪项验证失败
- 提供预期值/位置
- 建议纠正措施
- 提供故障排除步骤
```

**关键特性：**
- 输入验证
- 资源存在性检查
- 错误处理
- 有帮助的错误消息
- 优雅的失败处理

---

## 10. 环境感知命令

**使用场景：** 根据环境调整行为的命令

**文件：** `commands/run-checks.md`

```markdown
---
description: 运行适合当前环境的检查
argument-hint: [environment]
allowed-tools: Bash(*), Read
---

环境：$1

加载环境配置：@${CLAUDE_PLUGIN_ROOT}/config/$1-checks.json

确定检查级别：!`echo "$1" | grep -E "^prod$" && echo "FULL" || echo "BASIC"`

**生产环境：**
- 完整测试套件：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/test-full.sh`
- 安全扫描：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/security-scan.sh`
- 性能审计：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/perf-check.sh`
- 合规检查：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/compliance.sh`

**非生产环境：**
- 基础测试：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/test-basic.sh`
- 快速 lint：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/lint.sh`

根据环境要求分析结果：

**生产：** 所有检查必须通过，零严重问题
**预发布：** 无严重问题，警告可接受
**开发：** 仅关注阻塞性问题

报告状态并给出继续/阻止建议。
```

**关键特性：**
- 环境感知逻辑
- 条件执行
- 不同验证级别
- 针对每种环境的适当报告

---

## 常用模式汇总

### 模式：执行插件脚本
```markdown
!`node ${CLAUDE_PLUGIN_ROOT}/scripts/script-name.js $1`
```
用于：运行插件提供的 Node.js 脚本

### 模式：加载插件配置
```markdown
@${CLAUDE_PLUGIN_ROOT}/config/config-name.json
```
用于：加载插件配置文件

### 模式：使用插件模板
```markdown
@${CLAUDE_PLUGIN_ROOT}/templates/template-name.md
```
用于：使用插件模板进行生成

### 模式：调用 Agent
```markdown
启动 [agent-name] agent 执行 [任务描述]。
```
用于：将复杂任务委托给插件 agent

###