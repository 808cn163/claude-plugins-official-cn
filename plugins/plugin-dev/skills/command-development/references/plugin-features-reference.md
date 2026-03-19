# 插件专属命令功能参考

本参考文档涵盖 Claude Code 插件中捆绑命令的专属功能与模式。

## 目录

- [插件命令发现](#插件命令发现)
- [CLAUDE_PLUGIN_ROOT 环境变量](#claude_plugin_root-环境变量)
- [插件命令模式](#插件命令模式)
- [与插件组件集成](#与插件组件集成)
- [验证模式](#验证模式)

## 插件命令发现

### 自动发现

Claude Code 通过以下位置自动发现插件中的命令：

```
plugin-name/
├── commands/              # 自动发现的命令
│   ├── foo.md            # /foo (plugin:plugin-name)
│   └── bar.md            # /bar (plugin:plugin-name)
└── plugin.json           # 插件清单
```

**关键说明：**
- 命令在插件加载时被发现
- 无需手动注册
- 命令在 `/help` 中显示「(plugin:plugin-name)」标签
- 子目录创建命名空间

### 命名空间插件命令

将命令组织到子目录中进行逻辑分组：

```
plugin-name/
└── commands/
    ├── review/
    │   ├── security.md    # /security (plugin:plugin-name:review)
    │   └── style.md       # /style (plugin:plugin-name:review)
    └── deploy/
        ├── staging.md     # /staging (plugin:plugin-name:deploy)
        └── prod.md        # /prod (plugin:plugin-name:deploy)
```

**命名空间行为：**
- 子目录名称成为命名空间
- 在 `/help` 中显示为「(plugin:plugin-name:namespace)」
- 帮助组织相关命令
- 当插件有 5 个以上命令时使用

### 命令命名规范

**插件命令名称应当：**
1. 具有描述性且面向操作
2. 避免与常用命令名称冲突
3. 多词名称使用连字符
4. 考虑以插件名称作为前缀以确保唯一性

**示例：**
```
好的命名：
- /mylyn-sync          （插件专属前缀）
- /analyze-performance （描述性操作）
- /docker-compose-up   （目的明确）

避免使用：
- /test               （与常用名称冲突）
- /run                （过于通用）
- /do-stuff           （描述性不足）
```

## CLAUDE_PLUGIN_ROOT 环境变量

### 用途

`${CLAUDE_PLUGIN_ROOT}` 是插件命令中可用的特殊环境变量，解析为插件目录的绝对路径。

**重要原因：**
- 在插件内部实现可移植路径
- 允许引用插件文件和脚本
- 在不同安装环境中均可正常工作
- 多文件插件操作的必要条件

### 基本用法

引用插件内的文件：

```markdown
---
description: 使用插件脚本进行分析
allowed-tools: Bash(node:*), Read
---

运行分析：!`node ${CLAUDE_PLUGIN_ROOT}/scripts/analyze.js`

读取模板：@${CLAUDE_PLUGIN_ROOT}/templates/report.md
```

**展开为：**
```
运行分析：!`node /path/to/plugins/plugin-name/scripts/analyze.js`

读取模板：@/path/to/plugins/plugin-name/templates/report.md
```

### 常用模式

#### 1. 执行插件脚本

```markdown
---
description: 运行插件自定义 linter
allowed-tools: Bash(node:*)
---

Lint 结果：!`node ${CLAUDE_PLUGIN_ROOT}/bin/lint.js $1`

审查 lint 输出并建议修复方案。
```

#### 2. 加载配置文件

```markdown
---
description: 使用插件配置进行部署
allowed-tools: Read, Bash(*)
---

配置：@${CLAUDE_PLUGIN_ROOT}/config/deploy-config.json

使用上方配置将应用部署到 $1 环境。
```

#### 3. 访问插件资源

```markdown
---
description: 从模板生成报告
---

使用此模板：@${CLAUDE_PLUGIN_ROOT}/templates/api-report.md

按照模板格式为 @$1 生成报告。
```

#### 4. 多步骤插件工作流

```markdown
---
description: 完整插件工作流
allowed-tools: Bash(*), Read
---

第一步 - 准备：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/prepare.sh $1`
第二步 - 配置：@${CLAUDE_PLUGIN_ROOT}/config/$1.json
第三步 - 执行：!`${CLAUDE_PLUGIN_ROOT}/bin/execute $1`

审查结果并报告状态。
```

### 最佳实践

1. **插件内部路径始终使用此变量：**
   ```markdown
   # 正确
   @${CLAUDE_PLUGIN_ROOT}/templates/foo.md

   # 错误
   @./templates/foo.md  # 相对于当前目录，而非插件目录
   ```

2. **验证文件是否存在：**
   ```markdown
   ---
   description: 若存在则使用插件配置
   allowed-tools: Bash(test:*), Read
   ---

   !`test -f ${CLAUDE_PLUGIN_ROOT}/config.json && echo "exists" || echo "missing"`

   如果配置存在，则加载：@${CLAUDE_PLUGIN_ROOT}/config.json
   否则使用默认值……
   ```

3. **记录插件文件结构：**
   ```markdown
   <!--
   插件结构：
   ${CLAUDE_PLUGIN_ROOT}/
   ├── scripts/analyze.js  （分析脚本）
   ├── templates/          （报告模板）
   └── config/             （配置文件）
   -->
   ```

4. **与参数结合使用：**
   ```markdown
   运行：!`${CLAUDE_PLUGIN_ROOT}/bin/process.sh $1 $2`
   ```

### 故障排除

**变量未展开：**
- 确认命令是从插件加载的
- 检查是否允许 bash 执行
- 验证语法完全正确：`${CLAUDE_PLUGIN_ROOT}`

**文件未找到错误：**
- 验证文件存在于插件目录中
- 检查相对于插件根目录的文件路径是否正确
- 确认文件权限允许读取/执行

**路径包含空格：**
- Bash 命令自动处理空格
- 文件引用对路径中的空格同样有效
- 无需特殊引号

## 插件命令模式

### 模式一：基于配置的命令

加载插件专属配置的命令：

```markdown
---
description: 使用插件设置进行部署
allowed-tools: Read, Bash(*)
---

加载配置：@${CLAUDE_PLUGIN_ROOT}/deploy-config.json

使用以下内容部署到 $1 环境：
1. 上方的配置设置
2. 当前 git 分支：!`git branch --show-current`
3. 应用版本：!`cat package.json | grep version`

执行部署并监控进度。
```

**适用场景：** 需要在多次调用间保持一致设置的命令

### 模式二：基于模板的生成

使用插件模板的命令：

```markdown
---
description: 从模板生成文档
argument-hint: [component-name]
---

模板：@${CLAUDE_PLUGIN_ROOT}/templates/component-docs.md

按照模板结构为 $1 组件生成文档。
包含：
- 组件目的和用法
- API 参考
- 示例
- 测试指南
```

**适用场景：** 标准化输出生成

### 模式三：多脚本工作流

编排多个插件脚本的命令：

```markdown
---
description: 完整的构建和测试工作流
allowed-tools: Bash(*)
---

构建：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/build.sh`
验证：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/validate.sh`
测试：!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/test.sh`

审查所有输出并报告：
1. 构建状态
2. 验证结果
3. 测试结果
4. 建议的后续步骤
```

**适用场景：** 包含多个步骤的复杂插件工作流

### 模式四：环境感知命令

根据环境调整行为的命令：

```markdown
---
description: 根据环境进行部署
argument-hint: [dev|staging|prod]
---

环境配置：@${CLAUDE_PLUGIN_ROOT}/config/$1.json

环境检查：!`echo "正在部署到：$1"`

使用 $1 环境配置部署应用。
验证部署并运行冒烟测试。
```

**适用场景：** 在不同环境中行为不同的命令

### 模式五：插件数据管理

管理插件专属数据的命令：

```markdown
---
description: 将分析结果保存到插件缓存
allowed-tools: Bash(*), Read, Write
---

缓存目录：${CLAUDE_PLUGIN_ROOT}/cache/

分析 @$1 并将结果保存到缓存：
!`mkdir -p ${CLAUDE_PLUGIN_ROOT}/cache && date > ${CLAUDE_PLUGIN_ROOT}/cache/last-run.txt`

存储分析结果以供将来参考和对比。
```

**适用场景：** 需要持久化数据存储的命令

## 与插件组件集成

### 调用插件 Agent

命令可以通过 Task 工具触发插件 agent：

```markdown
---
description: 使用插件 agent 进行深度分析
argument-hint: [file-path]
---

使用 code-analyzer agent 对 @$1 发起深度代码分析。

Agent 将：
1. 分析代码结构
2. 识别模式
3. 提出改进建议
4. 生成详细报告

注意：此命令使用 Task 工具启动插件的 code-analyzer agent。
```

**关键说明：**
- Agent 必须在插件的 `agents/` 目录中定义
- Claude 将自动使用 Task 工具启动 agent
- Agent 可以访问相同的插件资源

### 调用插件技能

命令可以引用插件技能以获取专业知识：

```markdown
---
description: 按最佳实践编写 API 文档
argument-hint: [api-file]
---

按照我们的 API 文档规范为 @$1 中的 API 编写文档。

使用 api-docs-standards 技能确保文档包含：
- 每个端点的完整描述
- 请求/响应示例
- 错误处理文档
- 身份验证要求
```

**关键说明：**
- 技能通过名称引用
- 多个技能可在一个命令中组合使用
- 技能提供可复用的专业知识

### 使用插件钩子

命令可以触发或响应插件钩子：

```markdown
---
description: 带验证的部署命令
allowed-tools: Bash(*)
---

部署到 $1 前：
1. 运行预部署验证：!`bash ${CLAUDE_PLUGIN_ROOT}/hooks/pre-deploy.sh $1`
2. 检查测试：!`npm test`
3. 验证构建：!`npm run build`

验证通过后执行部署。
部署完成后触发 post-deploy 钩子。
```

## 验证模式

### 参数验证

在处理前验证用户输入：

```markdown
---
description: 带参数验证的命令
argument-hint: [environment]
---

验证环境参数：

VALID_ENVS="dev staging prod"

if ! echo "$VALID_ENVS" | grep -qw "$1"; then
  错误：无效的环境 "$1"

  有效选项：$VALID_ENVS

  用法：/deploy-command [dev|staging|prod]

  请以有效的环境重试。
  退出。
fi

继续使用已验证的环境 $1 执行……
```

### 前置条件检查

验证运行所需的前置条件：

```markdown
---
description: 带前置条件检查的命令
allowed-tools: Bash(*)
---

检查前置条件：

!`git rev-parse --git-dir 2>/dev/null || echo "NOT_GIT_REPO"`

如果上方输出包含 "NOT_GIT_REPO"，则：
  错误：此命令必须在 git 仓库中运行。
  请切换到 git 仓库并重试。
  退出。

!`test -f package.json && echo "HAS_PACKAGE" || echo "NO_PACKAGE"`

如果上方输出包含 "NO_PACKAGE"，则：
  错误：未找到 package.json。
  此命令需要 Node.js 项目。
  退出。

前置条件检查通过，继续执行……
```

### 安全验证

防止危险操作：

```markdown
---
description: 带安全检查的危险操作
allowed-tools: Bash(*)
---

安全检查：

当前分支：!`git branch --show-current`

如果当前分支为 "main" 或 "master"，则：
  警告：您即将在受保护的分支上执行操作！

  此操作将：
  - [描述后果]

  请确认：输入 "yes" 继续，或其他任意内容取消。

  等待确认……

在非保护分支上直接继续执行。
```

## 总结

插件命令通过以下方式提供强大的专属功能：

1. **自动发现**：无需手动注册即可加载命令
2. **可移植路径**：`${CLAUDE_PLUGIN_ROOT}` 确保跨环境兼容
3. **丰富模式**：配置、模板、工作流及环境感知等模式
4. **组件集成**：与