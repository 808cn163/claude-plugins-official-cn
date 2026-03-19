# 标准插件示例

一个包含命令、代理和技能的结构良好的插件。

## 目录结构

```
code-quality/
├── .claude-plugin/
│   └── plugin.json
├── commands/
│   ├── lint.md
│   ├── test.md
│   └── review.md
├── agents/
│   ├── code-reviewer.md
│   └── test-generator.md
├── skills/
│   ├── code-standards/
│   │   ├── SKILL.md
│   │   └── references/
│   │       └── style-guide.md
│   └── testing-patterns/
│       ├── SKILL.md
│       └── examples/
│           ├── unit-test.js
│           └── integration-test.js
├── hooks/
│   ├── hooks.json
│   └── scripts/
│       └── validate-commit.sh
└── scripts/
    ├── run-linter.sh
    └── generate-report.py
```

## 文件内容

### .claude-plugin/plugin.json

```json
{
  "name": "code-quality",
  "version": "1.0.0",
  "description": "综合性代码质量工具，包含代码检查、测试和代码审查自动化功能",
  "author": {
    "name": "质量团队",
    "email": "quality@example.com"
  },
  "homepage": "https://docs.example.com/plugins/code-quality",
  "repository": "https://github.com/example/code-quality-plugin",
  "license": "MIT",
  "keywords": ["code-quality", "linting", "testing", "code-review", "automation"]
}
```

### commands/lint.md

```markdown
---
name: lint
description: 对代码库运行代码检查
---

# Lint 命令

对项目代码库运行全面的代码检查。

## 流程

1. 检测项目类型和已安装的检查工具
2. 运行相应的检查工具（ESLint、Pylint、RuboCop 等）
3. 收集并格式化结果
4. 按文件位置和严重程度报告问题

## 实现

执行检查脚本：

\`\`\`bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/run-linter.sh
\`\`\`

解析输出并按以下分类展示问题：
- 严重问题（必须修复）
- 警告（建议修复）
- 风格建议（可选）

对每个问题展示：
- 文件路径和行号
- 问题描述
- 建议修复方案（如有）
```

### commands/test.md

```markdown
---
name: test
description: 运行测试套件并生成覆盖率报告
---

# Test 命令

执行项目测试套件并生成覆盖率报告。

## 流程

1. 识别测试框架（Jest、pytest、RSpec 等）
2. 运行所有测试
3. 生成覆盖率报告
4. 识别未覆盖的代码

## 输出

以结构化格式呈现结果：
- 测试摘要（通过/失败/跳过）
- 按文件的覆盖率百分比
- 关键未覆盖区域
- 失败测试详情

## 集成

测试完成后，提供以下选项：
- 修复失败的测试
- 为未测试代码生成测试（使用 test-generator 代理）
- 根据测试变更更新文档
```

### agents/code-reviewer.md

```markdown
---
description: 专业代码审查员，擅长识别 bug、安全问题和改进机会
capabilities:
  - 分析代码中的潜在 bug 和逻辑错误
  - 识别安全漏洞
  - 建议性能改进方案
  - 确保代码符合项目规范
  - 审查测试覆盖率的充分性
---

# 代码审查代理

专门用于全面代码审查的代理。

## 专业能力

- **Bug 检测**：逻辑错误、边界情况、错误处理
- **安全分析**：注入漏洞、认证问题、数据暴露
- **性能**：算法效率、资源使用、优化机会
- **规范符合性**：风格指南遵守、命名规范、文档
- **测试覆盖率**：测试用例充分性、缺失场景

## 审查流程

1. **初步扫描**：快速浏览明显问题
2. **深度分析**：逐行审查变更代码
3. **上下文评估**：检查对相关代码的影响
4. **最佳实践**：与项目和语言规范对比
5. **建议**：按优先级排列的改进列表

## 与技能的集成

自动加载 `code-standards` 技能以获取项目特定指南。

## 输出格式

对每个审查文件：
- 整体评估
- 严重问题（合并前必须修复）
- 重要问题（建议修复）
- 建议（锦上添花）
- 正面反馈（做得好的地方）
```

### agents/test-generator.md

```markdown
---
description: 通过代码分析生成全面的测试套件
capabilities:
  - 分析代码结构和逻辑流程
  - 为函数和方法生成单元测试
  - 为模块创建集成测试
  - 设计边界情况和错误条件测试
  - 建议测试夹具和模拟对象
---

# 测试生成代理

专门用于生成全面测试套件的代理。

## 专业能力

- **单元测试**：单个函数/方法测试
- **集成测试**：模块交互测试
- **边界情况**：边界条件、错误路径
- **测试组织**：正确的测试结构和命名
- **模拟**：适当使用 mock 和 stub

## 生成流程

1. **代码分析**：理解函数用途和逻辑
2. **路径识别**：映射所有执行路径
3. **输入设计**：创建覆盖所有路径的测试输入
4. **断言设计**：定义预期输出
5. **测试生成**：使用项目框架编写测试

## 与技能的集成

自动加载 `testing-patterns` 技能以获取项目特定测试规范。

## 测试质量

生成的测试包括：
- 正常路径场景
- 边界情况和边界条件
- 错误处理验证
- 外部依赖的模拟数据
- 清晰的测试描述
```

### hooks/hooks.json

```json
{
  "PreToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "修改代码前，请根据 code-standards 技能验证其是否符合编码规范。检查格式、命名规范和文档。若不符合规范，建议改进方案。",
          "timeout": 30
        }
      ]
    }
  ],
  "Stop": [
    {
      "matcher": ".*",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/hooks/scripts/validate-commit.sh",
          "timeout": 45
        }
      ]
    }
  ]
}
```

### hooks/scripts/validate-commit.sh

```bash
#!/bin/bash
# 任务完成前验证代码质量

set -e

# 检查是否有未提交的变更
if [[ -z $(git status -s) ]]; then
  echo '{"systemMessage": "无需验证的变更，任务完成。"}'
  exit 0
fi

# 对变更文件运行检查工具
CHANGED_FILES=$(git diff --name-only --cached | grep -E '\.(js|ts|py)$' || true)

if [[ -z "$CHANGED_FILES" ]]; then
  echo '{"systemMessage": "无代码文件变更，验证通过。"}'
  exit 0
fi

# 运行相应的检查工具
ISSUES=0

for file in $CHANGED_FILES; do
  case "$file" in
    *.js|*.ts)
      if ! npx eslint "$file" --quiet; then
        ISSUES=$((ISSUES + 1))
      fi
      ;;
    *.py)
      if ! python -m pylint "$file" --errors-only; then
        ISSUES=$((ISSUES + 1))
      fi
      ;;
  esac
done

if [[ $ISSUES -gt 0 ]]; then
  echo "{\"systemMessage\": \"发现 $ISSUES 个代码质量问题，请在完成前修复。\"}"
  exit 1
fi

echo '{"systemMessage": "代码质量检查通过，可以提交。"}'
exit 0
```

## 使用示例

### 运行命令

```
$ claude
> /lint
正在运行代码检查...

严重问题（2个）：
  src/api/users.js:45 - SQL 注入漏洞
  src/utils/helpers.js:12 - 未处理的 Promise rejection

警告（5个）：
  src/components/Button.tsx:23 - 缺少 PropTypes
  ...

风格建议（8个）：
  src/index.js:1 - 使用 const 替代 let
  ...

> /test
正在运行测试套件...

测试结果：
  ✓ 245 通过
  ✗ 3 失败
  ○ 2 跳过

覆盖率：87.3%

未测试文件：
  src/utils/cache.js - 0% 覆盖率
  src/api/webhooks.js - 23% 覆盖率

失败测试：
  1. User API › GET /users › 应处理分页
     期望 200，实际收到 500
  ...
```

### 使用代理

```
> 审查 src/api/users.js 中的变更

[自动选择 code-reviewer 代理]

代码审查：src/api/users.js

严重问题：
  1. 第 45 行：SQL 注入漏洞
     - 使用字符串拼接构建 SQL 查询
     - 替换为参数化查询
     - 优先级：严重

  2. 第 67 行：缺少错误处理
     - 数据库查询无 try/catch
     - 数据库错误可能导致服务崩溃
     - 优先级：高

建议：
  1. 第 23 行：考虑缓存用户数据
     - 频繁查询相同用户
     - 添加 Redis 缓存层
     - 优先级：中
```

## 关键点

1. **完整清单**：包含所有推荐的元数据字段
2. **多种组件**：命令、代理、技能、hooks
3. **丰富的技能**：包含详细信息的参考资料和示例
4. **自动化**：Hooks 自动强制执行规范
5. **集成**：各组件协同工作

## 适用场景

- 面向发行的生产级插件
- 团队协作工具
- 需要一致性强制执行的插件
- 具有多个入口点的复杂工作流
