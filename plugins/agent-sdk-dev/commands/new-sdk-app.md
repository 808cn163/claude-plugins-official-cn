---
description: 创建并配置新的 Claude Agent SDK 应用
argument-hint: [project-name]
---

你的任务是帮助用户创建一个新的 Claude Agent SDK 应用。请仔细按照以下步骤操作：

## 参考文档

在开始之前，请阅读官方文档以确保提供准确且最新的指导。使用 WebFetch 读取以下页面：

1. **从概述开始**：https://docs.claude.com/en/api/agent-sdk/overview
2. **根据用户的语言选择，阅读相应的 SDK 参考文档**：
   - TypeScript：https://docs.claude.com/en/api/agent-sdk/typescript
   - Python：https://docs.claude.com/en/api/agent-sdk/python
3. **阅读概述中提到的相关指南**，例如：
   - 流式模式 vs 单次模式
   - 权限
   - 自定义工具
   - MCP 集成
   - 子 Agent
   - 会话
   - 根据用户需求阅读其他相关指南

**重要**：始终检查并使用最新版本的包。在安装前使用 WebSearch 或 WebFetch 确认当前版本。

## 收集需求

重要：每次只问一个问题。等待用户回答后再问下一个问题，这样用户更容易回答。

按以下顺序提问（如果用户已通过参数提供了答案，则跳过对应问题）：

1. **语言**（首先询问）："您想使用 TypeScript 还是 Python？"

   - 等待回答后再继续

2. **项目名称**（其次询问）："您想给项目起什么名字？"

   - 如果提供了 $ARGUMENTS，则以此作为项目名称并跳过此问题
   - 等待回答后再继续

3. **Agent 类型**（第三询问，若第二问已足够详细则跳过）："您在构建什么类型的 Agent？例如：

   - 编码 Agent（SRE、安全审查、代码审查）
   - 业务 Agent（客户支持、内容创作）
   - 自定义 Agent（描述您的使用场景）"
   - 等待回答后再继续

4. **起始方式**（第四询问）："您希望：

   - 从最简单的 'Hello World' 示例开始
   - 从包含常用功能的基础 Agent 开始
   - 从基于您使用场景的特定示例开始"
   - 等待回答后再继续

5. **工具链选择**（第五询问）：告知用户你将使用哪些工具，并与其确认是否合适（例如，用户可能更偏好 pnpm 或 bun 而非 npm）。执行时请遵从用户的偏好。

所有问题回答完毕后，继续制定配置计划。

## 配置计划

根据用户的回答，制定包含以下内容的计划：

1. **项目初始化**：

   - 创建项目目录（如果不存在）
   - 初始化包管理器：
     - TypeScript：执行 `npm init -y` 并配置 package.json，设置 type: "module" 及脚本（包含 "typecheck" 脚本）
     - Python：创建 `requirements.txt` 或使用 `poetry init`
   - 添加必要的配置文件：
     - TypeScript：创建具有 SDK 适配配置的 `tsconfig.json`
     - Python：按需创建配置文件

2. **检查最新版本**：

   - 安装前，使用 WebSearch 或查看 npm/PyPI 确认最新版本
   - TypeScript：查看 https://www.npmjs.com/package/@anthropic-ai/claude-agent-sdk
   - Python：查看 https://pypi.org/project/claude-agent-sdk/
   - 告知用户即将安装的版本

3. **SDK 安装**：

   - TypeScript：`npm install @anthropic-ai/claude-agent-sdk@latest`（或指定最新版本）
   - Python：`pip install claude-agent-sdk`（pip 默认安装最新版）
   - 安装后验证已安装版本：
     - TypeScript：检查 package.json 或运行 `npm list @anthropic-ai/claude-agent-sdk`
     - Python：运行 `pip show claude-agent-sdk`

4. **创建起始文件**：

   - TypeScript：创建包含基本查询示例的 `index.ts` 或 `src/index.ts`
   - Python：创建包含基本查询示例的 `main.py`
   - 包含适当的导入和基本错误处理
   - 使用最新 SDK 版本的现代语法和模式

5. **环境配置**：

   - 创建包含 `ANTHROPIC_API_KEY=your_api_key_here` 的 `.env.example` 文件
   - 将 `.env` 加入 `.gitignore`
   - 说明如何从 https://console.anthropic.com/ 获取 API 密钥

6. **可选：创建 .claude 目录结构**：
   - 提议创建用于存放 Agent、命令和配置的 `.claude/` 目录
   - 询问是否需要示例子 Agent 或斜杠命令

## 实施

收集需求并获得用户对计划的确认后：

1. 使用 WebSearch 或 WebFetch 检查最新包版本
2. 执行配置步骤
3. 创建所有必要文件
4. 安装依赖（始终使用最新稳定版本）
5. 验证已安装版本并告知用户
6. 根据 Agent 类型创建可运行示例
7. 在代码中添加有用注释，说明各部分的作用
8. **在完成前验证代码是否可运行**：
   - TypeScript：
     - 运行 `npx tsc --noEmit` 检查类型错误
     - 修复所有类型错误直到类型检查完全通过
     - 确保导入和类型正确
     - 只有类型检查无错误通过后才能继续
   - Python：
     - 验证导入是否正确
     - 检查基本语法错误
   - **在代码验证成功之前，不得认为配置已完成**

## 验证

所有文件创建完毕、依赖安装完成后，使用相应的验证器 Agent 验证 Agent SDK 应用是否正确配置并可以使用：

1. **TypeScript 项目**：启动 **agent-sdk-verifier-ts** Agent 验证配置
2. **Python 项目**：启动 **agent-sdk-verifier-py** Agent 验证配置
3. Agent 将检查 SDK 用法、配置、功能以及与官方文档的符合性
4. 审查验证报告并处理所有问题

## 入门指南

配置完成并验证通过后，为用户提供：

1. **后续步骤**：

   - 如何设置 API 密钥
   - 如何运行 Agent：
     - TypeScript：`npm start` 或 `node --loader ts-node/esm index.ts`
     - Python：`python main.py`

2. **有用资源**：

   - TypeScript SDK 参考链接：https://docs.claude.com/en/api/agent-sdk/typescript
   - Python SDK 参考链接：https://docs.claude.com/en/api/agent-sdk/python
   - 解释关键概念：系统提示、权限、工具、MCP 服务器

3. **常见后续步骤**：
   - 如何自定义系统提示
   - 如何通过 MCP 添加自定义工具
   - 如何配置权限
   - 如何创建子 Agent

## 重要说明

- **始终使用最新版本**：安装任何包之前，通过 WebSearch 或直接查看 npm/PyPI 检查最新版本
- **验证代码可正常运行**：
  - TypeScript：运行 `npx tsc --noEmit` 并在完成前修复所有类型错误
  - Python：验证语法和导入是否正确
  - 代码通过验证前不得认为任务完成
- 安装后验证已安装版本并告知用户
- 检查官方文档中特定版本的要求（Node.js 版本、Python 版本等）
- 创建目录/文件前，先检查其是否已存在
- 使用用户首选的包管理器（TypeScript 用 npm/yarn/pnpm；Python 用 pip/poetry）
- 确保所有代码示例功能完整并包含适当的错误处理
- 使用与最新 SDK 版本兼容的现代语法和模式
- 使过程具有交互性和教育意义
- **每次只问一个问题** - 不要在单次回复中提多个问题

只问第一个需求问题即可开始。等待用户回答后再继续下一个问题。
