# 代理触发示例：最佳实践

编写代理描述中有效 `<example>` 块的完整指南，确保可靠触发。

## 示例块格式

触发示例的标准格式：

```markdown
<example>
Context: [描述情境——是什么导致了这次交互]
user: "[用户的确切消息或请求]"
assistant: "[Claude 在触发代理前的响应]"
<commentary>
[解释为什么应该在此场景中触发该代理]
</commentary>
assistant: "[Claude 触发代理的方式——通常是「我将使用 [agent-name] 代理……」]"
</example>
```

## 优质示例的构成要素

### Context（情境）

**作用：** 交代背景——用户消息之前发生了什么

**好的情境：**
```
Context: 用户刚实现了新的认证功能
Context: 用户创建了 PR 并希望进行审查
Context: 用户正在调试测试失败
Context: 编写了多个函数但没有文档
```

**不好的情境：**
```
Context: 用户需要帮助（过于模糊）
Context: 正常使用（不够具体）
```

### 用户消息

**作用：** 展示应触发代理的确切措辞

**好的用户消息：**
```
user: "我已添加 OAuth 流程，能帮我检查一下吗？"
user: "审查 PR #123"
user: "这个测试为什么会失败？"
user: "为这些函数添加文档"
```

**变换措辞：**
对于相同意图，包含不同措辞的多个示例：
```
示例 1：user: "审查我的代码"
示例 2：user: "能帮我检查这个实现吗？"
示例 3：user: "看一下我的改动"
```

### 助手响应（触发前）

**作用：** 展示 Claude 在启动代理前说什么

**好的响应：**
```
assistant: "我来分析你的 OAuth 实现。"
assistant: "让我为你审查那个 PR。"
assistant: "我来调查测试失败的原因。"
```

**主动触发示例：**
```
assistant: "很好！现在让我审查代码质量。"
<commentary>
代码刚编写完成，主动触发审查代理。
</commentary>
```

### Commentary（注释）

**作用：** 解释推理——为什么应该触发此代理

**好的注释：**
```
<commentary>
用户明确请求代码审查，触发 code-reviewer 代理。
</commentary>

<commentary>
代码实现完成后，主动使用审查代理检查质量。
</commentary>

<commentary>
PR 分析请求符合 pr-analyzer 代理的专长。
</commentary>
```

**包含决策逻辑：**
```
<commentary>
用户编写了测试（使用了 Test 工具）。test-analyzer 代理应在继续之前检查测试质量和覆盖率。
</commentary>
```

### 助手响应（触发时）

**作用：** 展示 Claude 如何调用代理

**标准模式：**
```
assistant: "我将使用 [agent-name] 代理来 [将要做的事情]。"
```

**示例：**
```
assistant: "我将使用 code-reviewer 代理分析这些变更。"
assistant: "让我使用 test-generator 代理创建全面的测试。"
assistant: "我将使用 security-analyzer 代理检查安全漏洞。"
```

## 示例类型

### 类型一：明确请求

用户直接请求代理所做的事：

```markdown
<example>
Context: 用户明确请求安全分析
user: "检查我的代码是否存在安全漏洞"
assistant: "我将使用 security-analyzer 代理进行全面的安全审查。"
<commentary>
直接的安全分析请求触发 security-analyzer 代理。
</commentary>
</example>
```

### 类型二：主动触发

代理在相关工作完成后主动触发，无需明确请求：

```markdown
<example>
Context: 用户刚实现了数据库查询
user: "我已添加用户搜索功能"
assistant: "很好！让我检查一下安全性。"
<commentary>
数据库代码已编写。主动触发 security-analyzer 检查 SQL 注入和其他数据库安全问题。
</commentary>
assistant: "我将使用 security-analyzer 代理检查数据库代码。"
</example>
```

### 类型三：隐式请求

用户暗示需求，而非直接表达：

```markdown
<example>
Context: 用户提到代码难以理解
user: "这段代码很混乱，难以跟进"
assistant: "我可以帮助改善代码清晰度。"
<commentary>
用户指出了复杂性问题。触发 code-simplifier 代理进行重构，提升可读性。
</commentary>
assistant: "我将使用 code-simplifier 代理提供改进建议。"
</example>
```

### 类型四：工具使用模式

代理基于之前的工具使用情况触发：

```markdown
<example>
Context: 用户对测试文件进行了多次编辑
user: "我已更新了所有测试"
assistant: "很好！让我验证测试质量。"
<commentary>
多次使用 Edit 工具编辑测试文件。主动触发 test-quality-analyzer 确保测试遵循最佳实践。
</commentary>
assistant: "我将使用 test-quality-analyzer 代理审查这些测试。"
</example>
```

## 多示例策略

### 覆盖不同措辞

```markdown
<example>
user: "审查我的代码"
[...]
</example>

<example>
user: "能帮我检查这个实现吗？"
[...]
</example>

<example>
user: "看一下这些改动"
[...]
</example>
```

### 覆盖主动触发和被动触发

```markdown
<example>
Context: 用户明确请求审查
user: "审查我的代码问题"
[...]
</example>

<example>
Context: 用户编写代码后
user: "我已实现了这个功能"
assistant: "很好！现在让我审查一下。"
<commentary>
代码已编写，主动审查。
</commentary>
[...]
</example>
```

### 覆盖边界情况

```markdown
<example>
Context: 典型使用
user: "检查我的 PR"
[...]
</example>

<example>
Context: 需要深度分析的大型 PR
user: "这是一个很大的 PR，能做深度审查吗？"
[...]
<commentary>
提到了大型 PR，使用深度分析模式。
</commentary>
</example>
```

## 常见错误

### 缺少 Context

```markdown
<example>
user: "审查我的代码"
assistant: "我将使用 code-reviewer 代理。"
</example>
```

**为何不好：** 没有关于此请求背景的信息。

### 包含 Context 的正确写法

```markdown
<example>
Context: 用户刚完成认证功能的实现
user: "审查我的代码"
assistant: "我将使用 code-reviewer 代理分析认证实现。"
<commentary>
认证代码已编写，审查安全性和最佳实践。
</commentary>
</example>
```

### 没有 Commentary

```markdown
<example>
Context: 用户请求审查
user: "检查我的改动"
assistant: "我将使用 reviewer 代理。"
</example>
```

**为何不好：** 没有解释代理触发的原因。

### 包含 Commentary 的正确写法

```markdown
<example>
Context: 用户在修改后请求审查
user: "检查我的改动"
assistant: "我将使用 code-reviewer 代理分析这些修改。"
<commentary>
代码审查请求触发代理，检查质量、安全性和规范符合性。
</commentary>
</example>
```

### 代理直接响应而非触发

```markdown
<example>
user: "审查我的代码"
assistant: "我发现了以下问题：[列出问题]"
</example>
```

**为何不好：** 显示的是代理的输出，而非触发过程。

### 展示触发的正确写法

```markdown
<example>
user: "审查我的代码"
assistant: "我将使用 code-reviewer 代理进行审查。"
<commentary>
审查请求触发该代理。
</commentary>
</example>
```

## 需要多少个示例？

### 最少：2 个示例

至少覆盖：
1. 明确请求
2. 一个变体或主动触发

### 建议：3–4 个示例

覆盖：
1. 明确请求（直接询问）
2. 隐式请求（用户暗示需求）
3. 主动触发（相关工作完成后）
4. 边界情况或特定场景

### 最多：6 个示例

超过 6 个会使描述过长。重点关注最重要的场景。

## 模板库

### 代码审查代理

```markdown
<example>
Context: 用户刚实现了新功能
user: "我已添加用户注册功能"
assistant: "很好！让我审查代码质量。"
<commentary>
代码已编写，主动触发 code-reviewer 代理。
</commentary>
assistant: "我将使用 code-reviewer 代理分析这个实现。"
</example>

<example>
Context: 用户明确请求审查
user: "能帮我审查代码问题吗？"
assistant: "我将使用 code-reviewer 代理进行全面审查。"
<commentary>
明确的审查请求触发该代理。
</commentary>
</example>
```

### 测试生成代理

```markdown
<example>
Context: 用户实现了没有测试的函数
user: "我已添加数据处理函数"
assistant: "很好！让我为这些函数生成测试。"
<commentary>
新代码没有测试，主动触发 test-generator 代理。
</commentary>
assistant: "我将使用 test-generator 代理创建全面的测试。"
</example>

<example>
Context: 用户明确请求测试
user: "为我的代码生成测试"
assistant: "我将使用 test-generator 代理创建完整的测试套件。"
<commentary>
直接的测试生成请求触发该代理。
</commentary>
</example>
```

### 文档代理

```markdown
<example>
Context: 用户添加了新的 API 端点
user: "我已实现 REST API 端点"
assistant: "我来为这些端点编写文档。"
<commentary>
新的 API 代码，主动生成文档。
</commentary>
assistant: "我将使用 api-docs-writer 代理创建全面的文档。"
</example>

<example>
Context: 用户请求文档
user: "为这个 API 编写文档"
assistant: "我将使用 api-docs-writer 代理生成清晰的文档。"
<commentary>
文档请求触发该代理。
</commentary>
</example>
```

### 验证代理

```markdown
<example>
Context: 用户准备提交变更
user: "我准备好提交这段代码了"
assistant: "让我先验证一下。"
<commentary>
提交前，主动使用 code-validator 代理进行验证。
</commentary>
assistant: "我将使用 code-validator 代理检查问题。"
</example>

<example>
Context: 用户请求验证
user: "验证我的实现"
assistant: "我将使用 code-validator 代理验证正确性。"
<commentary>
明确的验证请求触发该代理。
</commentary>
</example>
```

## 调试触发问题

### 代理未触发

**检查：**
1. 示例是否包含用户消息中的相关关键词
2. Context 是否与实际使用场景匹配
3. Commentary 是否清晰解释了触发逻辑
4. 示例中助手是否展示了 Agent 工具的使用

**修复：**
添加更多覆盖不同措辞的示例。

### 代理触发过于频繁

**检查：**
1. 示例是否过于宽泛或通用
2. 触发条件是否与其他代理重叠
3. Commentary 是否没有区分何时不应使用

**修复：**
使示例更具体，添加负面示例。

###