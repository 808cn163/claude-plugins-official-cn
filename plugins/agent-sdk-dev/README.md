# Agent SDK 开发插件

用于创建和验证 Claude Agent SDK 应用的综合插件，支持 Python 和 TypeScript。

## 概述

Agent SDK 开发插件简化了构建 Agent SDK 应用的完整生命周期，从初始脚手架搭建到按最佳实践进行验证。它帮助你快速使用最新 SDK 版本启动新项目，并确保你的应用遵循官方文档规范。

## 功能特性

### 命令：`/new-sdk-app`

交互式命令，引导你创建新的 Claude Agent SDK 应用。

**功能说明：**
- 询问项目相关问题（语言、名称、Agent 类型、起始方式）
- 检查并安装最新 SDK 版本
- 创建所有必要的项目文件和配置
- 配置环境文件（.env.example、.gitignore）
- 提供根据你的使用场景定制的可运行示例
- 执行类型检查（TypeScript）或语法验证（Python）
- 使用相应的验证器 Agent 自动验证配置

**用法：**
```bash
/new-sdk-app my-project-name
```

或直接运行：
```bash
/new-sdk-app
```

命令将交互式地询问：
1. 语言选择（TypeScript 或 Python）
2. 项目名称（如未提供）
3. Agent 类型（编码、业务、自定义）
4. 起始方式（最简示例、基础示例或特定场景示例）
5. 工具链偏好（npm/yarn/pnpm 或 pip/poetry）

**示例：**
```bash
/new-sdk-app customer-support-agent
# → 为客户支持 Agent 创建新的 Agent SDK 项目
# → 配置 TypeScript 或 Python 环境
# → 安装最新 SDK 版本
# → 自动验证配置
```

### Agent：`agent-sdk-verifier-py`

全面验证 Python Agent SDK 应用的正确配置和最佳实践。

**验证检查项：**
- SDK 安装及版本
- Python 环境配置（requirements.txt、pyproject.toml）
- SDK 用法和使用模式
- Agent 初始化及配置
- 环境与安全（.env、API 密钥）
- 错误处理和功能完整性
- 文档完整性

**使用时机：**
- 创建新 Python SDK 项目之后
- 修改现有 Python SDK 应用之后
- 部署 Python SDK 应用之前

**用法：**
在 `/new-sdk-app` 创建 Python 项目后，该 Agent 会自动运行；也可以通过以下方式手动触发：
```
"验证我的 Python Agent SDK 应用"
"检查我的 SDK 应用是否遵循最佳实践"
```

**输出内容：**
提供包含以下内容的综合报告：
- 总体状态（通过 / 通过但有警告 / 失败）
- 影响功能的关键问题
- 次优模式的警告
- 已通过检查项列表
- 附带 SDK 文档引用的具体改进建议

### Agent：`agent-sdk-verifier-ts`

全面验证 TypeScript Agent SDK 应用的正确配置和最佳实践。

**验证检查项：**
- SDK 安装及版本
- TypeScript 配置（tsconfig.json）
- SDK 用法和使用模式
- 类型安全及导入
- Agent 初始化及配置
- 环境与安全（.env、API 密钥）
- 错误处理和功能完整性
- 文档完整性

**使用时机：**
- 创建新 TypeScript SDK 项目之后
- 修改现有 TypeScript SDK 应用之后
- 部署 TypeScript SDK 应用之前

**用法：**
在 `/new-sdk-app` 创建 TypeScript 项目后，该 Agent 会自动运行；也可以通过以下方式手动触发：
```
"验证我的 TypeScript Agent SDK 应用"
"检查我的 SDK 应用是否遵循最佳实践"
```

**输出内容：**
提供包含以下内容的综合报告：
- 总体状态（通过 / 通过但有警告 / 失败）
- 影响功能的关键问题
- 次优模式的警告
- 已通过检查项列表
- 附带 SDK 文档引用的具体改进建议

## 工作流示例

以下是使用本插件的典型工作流：

1. **创建新项目：**
```bash
/new-sdk-app code-reviewer-agent
```

2. **回答交互式问题：**
```
语言：TypeScript
Agent 类型：编码 Agent（代码审查）
起始方式：包含常用功能的基础 Agent
```

3. **自动验证：**
命令自动运行 `agent-sdk-verifier-ts`，确保所有配置正确。

4. **开始开发：**
```bash
# 设置 API 密钥
echo "ANTHROPIC_API_KEY=your_key_here" > .env

# 运行 Agent
npm start
```

5. **修改后验证：**
```
"验证我的 SDK 应用"
```

## 安装

本插件包含在 Claude Code 仓库中。使用方式：

1. 确保已安装 Claude Code
2. 插件命令和 Agent 将自动可用

## 最佳实践

- **始终使用最新 SDK 版本**：`/new-sdk-app` 会自动检查并安装最新版本
- **部署前验证**：在部署到生产环境前运行验证 Agent
- **保护 API 密钥安全**：切勿提交 `.env` 文件或在代码中硬编码 API 密钥
- **遵循 SDK 文档**：验证 Agent 会对照官方模式进行检查
- **TypeScript 项目定期做类型检查**：定期运行 `npx tsc --noEmit`
- **测试你的 Agent**：为 Agent 功能创建测试用例

## 相关资源

- [Agent SDK 概述](https://docs.claude.com/en/api/agent-sdk/overview)
- [TypeScript SDK 参考](https://docs.claude.com/en/api/agent-sdk/typescript)
- [Python SDK 参考](https://docs.claude.com/en/api/agent-sdk/python)
- [Agent SDK 示例](https://docs.claude.com/en/api/agent-sdk/examples)

## 故障排查

### TypeScript 项目中的类型错误

**问题**：创建 TypeScript 项目后出现类型错误

**解决方案**：
- `/new-sdk-app` 命令会自动执行类型检查
- 如果错误持续存在，请确认使用的是最新 SDK 版本
- 验证 `tsconfig.json` 是否符合 SDK 要求

### Python 导入错误

**问题**：无法从 `claude_agent_sdk` 导入

**解决方案**：
- 确保已安装依赖：`pip install -r requirements.txt`
- 如果使用了虚拟环境，请先激活它
- 检查 SDK 是否已安装：`pip show claude-agent-sdk`

### 验证报告含有警告

**问题**：验证 Agent 报告包含警告

**解决方案**：
- 查看报告中的具体警告
- 参考提供的 SDK 文档链接
- 警告不影响功能运行，但指出了可改进的地方

## 作者

Ashwin Bhat (ashwin@anthropic.com)

## 版本

1.0.0
