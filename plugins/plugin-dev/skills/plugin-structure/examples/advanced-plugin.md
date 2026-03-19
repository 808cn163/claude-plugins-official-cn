# 高级插件示例

一个集成 MCP 且具有高级组织结构的复杂企业级插件。

## 目录结构

```
enterprise-devops/
├── .claude-plugin/
│   └── plugin.json
├── commands/
│   ├── ci/
│   │   ├── build.md
│   │   ├── test.md
│   │   └── deploy.md
│   ├── monitoring/
│   │   ├── status.md
│   │   └── logs.md
│   └── admin/
│       ├── configure.md
│       └── manage.md
├── agents/
│   ├── orchestration/
│   │   ├── deployment-orchestrator.md
│   │   └── rollback-manager.md
│   └── specialized/
│       ├── kubernetes-expert.md
│       ├── terraform-expert.md
│       └── security-auditor.md
├── skills/
│   ├── kubernetes-ops/
│   │   ├── SKILL.md
│   │   ├── references/
│   │   │   ├── deployment-patterns.md
│   │   │   ├── troubleshooting.md
│   │   │   └── security.md
│   │   ├── examples/
│   │   │   ├── basic-deployment.yaml
│   │   │   ├── stateful-set.yaml
│   │   │   └── ingress-config.yaml
│   │   └── scripts/
│   │       ├── validate-manifest.sh
│   │       └── health-check.sh
│   ├── terraform-iac/
│   │   ├── SKILL.md
│   │   ├── references/
│   │   │   └── best-practices.md
│   │   └── examples/
│   │       └── module-template/
│   └── ci-cd-pipelines/
│       ├── SKILL.md
│       └── references/
│           └── pipeline-patterns.md
├── hooks/
│   ├── hooks.json
│   └── scripts/
│       ├── security/
│       │   ├── scan-secrets.sh
│       │   ├── validate-permissions.sh
│       │   └── audit-changes.sh
│       ├── quality/
│       │   ├── check-config.sh
│       │   └── verify-tests.sh
│       └── workflow/
│           ├── notify-team.sh
│           └── update-status.sh
├── .mcp.json
├── servers/
│   ├── kubernetes-mcp/
│   │   ├── index.js
│   │   ├── package.json
│   │   └── lib/
│   ├── terraform-mcp/
│   │   ├── main.py
│   │   └── requirements.txt
│   └── github-actions-mcp/
│       ├── server.js
│       └── package.json
├── lib/
│   ├── core/
│   │   ├── logger.js
│   │   ├── config.js
│   │   └── auth.js
│   ├── integrations/
│   │   ├── slack.js
│   │   ├── pagerduty.js
│   │   └── datadog.js
│   └── utils/
│       ├── retry.js
│       └── validation.js
└── config/
    ├── environments/
    │   ├── production.json
    │   ├── staging.json
    │   └── development.json
    └── templates/
        ├── deployment.yaml
        └── service.yaml
```

## 文件内容

### .claude-plugin/plugin.json

```json
{
  "name": "enterprise-devops",
  "version": "2.3.1",
  "description": "面向企业 CI/CD 流水线、基础设施管理和监控的综合性 DevOps 自动化工具",
  "author": {
    "name": "DevOps 平台团队",
    "email": "devops-platform@company.com",
    "url": "https://company.com/teams/devops"
  },
  "homepage": "https://docs.company.com/plugins/devops",
  "repository": {
    "type": "git",
    "url": "https://github.com/company/devops-plugin.git"
  },
  "license": "Apache-2.0",
  "keywords": [
    "devops",
    "ci-cd",
    "kubernetes",
    "terraform",
    "automation",
    "infrastructure",
    "deployment",
    "monitoring"
  ],
  "commands": [
    "./commands/ci",
    "./commands/monitoring",
    "./commands/admin"
  ],
  "agents": [
    "./agents/orchestration",
    "./agents/specialized"
  ],
  "hooks": "./hooks/hooks.json",
  "mcpServers": "./.mcp.json"
}
```

### .mcp.json

```json
{
  "mcpServers": {
    "kubernetes": {
      "command": "node",
      "args": ["${CLAUDE_PLUGIN_ROOT}/servers/kubernetes-mcp/index.js"],
      "env": {
        "KUBECONFIG": "${KUBECONFIG}",
        "K8S_NAMESPACE": "${K8S_NAMESPACE:-default}"
      }
    },
    "terraform": {
      "command": "python",
      "args": ["${CLAUDE_PLUGIN_ROOT}/servers/terraform-mcp/main.py"],
      "env": {
        "TF_STATE_BUCKET": "${TF_STATE_BUCKET}",
        "AWS_REGION": "${AWS_REGION}"
      }
    },
    "github-actions": {
      "command": "node",
      "args": ["${CLAUDE_PLUGIN_ROOT}/servers/github-actions-mcp/server.js"],
      "env": {
        "GITHUB_TOKEN": "${GITHUB_TOKEN}",
        "GITHUB_ORG": "${GITHUB_ORG}"
      }
    }
  }
}
```

### commands/ci/build.md

```markdown
---
name: build
description: 触发并监控 CI 构建流水线
---

# 构建命令

触发 CI/CD 构建流水线并实时监控进度。

## 流程

1. **验证**：检查前置条件
   - 验证分支状态
   - 检查是否有未提交的变更
   - 验证配置文件

2. **触发**：通过 MCP 服务器启动构建
   \`\`\`javascript
   // 使用 github-actions MCP 服务器
   const build = await tools.github_actions_trigger_workflow({
     workflow: 'build.yml',
     ref: currentBranch
   })
   \`\`\`

3. **监控**：跟踪构建进度
   - 实时显示日志
   - 逐步展示测试结果
   - 失败时发出告警

4. **报告**：汇总结果
   - 构建状态
   - 测试覆盖率
   - 性能指标
   - 部署就绪状态

## 集成

构建成功后：
- 提供部署到预发布环境的选项
- 建议性能优化
- 生成部署检查清单
```

### agents/orchestration/deployment-orchestrator.md

```markdown
---
description: 负责协调复杂的多环境部署，具备回滚能力和健康监控功能
capabilities:
  - 规划并执行多阶段部署
  - 协调服务依赖关系
  - 监控部署健康状态
  - 执行自动回滚
  - 管理部署审批流程
---

# 部署编排代理

专门用于跨多个环境协调复杂部署的代理。

## 专业能力

- **部署策略**：蓝绿部署、金丝雀发布、滚动更新
- **依赖管理**：服务启动顺序、依赖注入
- **健康监控**：服务健康检查、指标验证
- **回滚自动化**：故障检测后自动回滚
- **审批工作流**：多阶段审批流程

## 编排流程

1. **规划阶段**
   - 分析部署需求
   - 识别服务依赖
   - 生成部署计划
   - 制定回滚策略

2. **验证阶段**
   - 验证环境就绪状态
   - 检查资源可用性
   - 验证配置文件
   - 运行部署前测试

3. **执行阶段**
   - 按依赖顺序部署服务
   - 每个阶段后监控健康状态
   - 验证指标和日志
   - 成功后推进至下一阶段

4. **验收阶段**
   - 运行冒烟测试
   - 验证服务集成
   - 检查性能指标
   - 确认部署成功

5. **回滚阶段**（如需）
   - 检测故障条件
   - 执行回滚计划
   - 恢复至上一个状态
   - 通知相关人员

## MCP 集成

使用多个 MCP 服务器：
- `kubernetes`：部署和管理容器
- `terraform`：基础设施供给
- `github-actions`：触发部署流水线

## 监控集成

通过 lib 与监控工具集成：
\`\`\`javascript
const { DatadogClient } = require('${CLAUDE_PLUGIN_ROOT}/lib/integrations/datadog')
const metrics = await DatadogClient.getMetrics(service, timeRange)
\`\`\`

## 通知集成

通过 Slack 和 PagerDuty 发送更新：
\`\`\`javascript
const { SlackClient } = require('${CLAUDE_PLUGIN_ROOT}/lib/integrations/slack')
await SlackClient.notify({
  channel: '#deployments',
  message: '部署已开始',
  metadata: deploymentPlan
})
\`\`\`
```

### hooks/hooks.json

```json
{
  "PreToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/hooks/scripts/security/scan-secrets.sh",
          "timeout": 30
        }
      ]
    },
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "评估此 bash 命令是否适合在生产环境中执行。检查破坏性操作、缺失的保护措施和潜在安全问题。命令应具有幂等性且可回滚。",
          "timeout": 20
        }
      ]
    }
  ]
}
```

## 关键设计决策

### 为什么用多个命令目录？

该插件将命令分为三个目录：
- `commands/`：日常开发命令
- `admin-commands/`：管理员专用命令
- `workflow-commands/`：自动化工作流

这样可以按角色限制访问，并保持关注点分离。

### 为什么用多个 MCP 服务器？

- **local-db**：本地 SQLite，低延迟数据访问
- **cloud-api**：带 OAuth 的托管服务
- **internal-service**：内部 REST API

每个服务器针对不同用途优化。

### Hook 安全分层

PreToolUse hooks 按顺序运行：
1. 安全验证（最高优先级）
2. 质量检查
3. 工作流强制执行

任一 hook 失败即阻止操作。

## 使用场景

此高级结构适用于：
- 企业级插件
- 多团队开发
- 复杂安全要求
- 多服务集成
- 需要细粒度访问控制的插件

