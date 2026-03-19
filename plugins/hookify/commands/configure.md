---
description: 交互式启用或禁用 hookify 规则
allowed-tools: ["Glob", "Read", "Edit", "AskUserQuestion", "Skill"]
---

# 配置 Hookify 规则

**首先加载 hookify:writing-rules 技能**以了解规则格式。

使用交互式界面启用或禁用现有的 hookify 规则。

## 步骤

### 1. 查找现有规则

使用 Glob 工具查找所有 hookify 规则文件：
```
pattern: ".claude/hookify.*.local.md"
```

如果未找到规则，通知用户：
```
尚未配置任何 hookify 规则。使用 `/hookify` 创建你的第一条规则。
```

### 2. 读取当前状态

对于每个规则文件：
- 读取文件
- 从前置元数据中提取 `name` 和 `enabled` 字段
- 建立带有当前状态的规则列表

### 3. 询问用户要切换哪些规则

使用 AskUserQuestion 让用户选择规则：

```json
{
  "questions": [
    {
      "question": "你想启用或禁用哪些规则？",
      "header": "配置",
      "multiSelect": true,
      "options": [
        {
          "label": "warn-dangerous-rm（当前已启用）",
          "description": "对 rm -rf 命令发出警告"
        },
        {
          "label": "warn-console-log（当前已禁用）",
          "description": "对代码中的 console.log 发出警告"
        },
        {
          "label": "require-tests（当前已启用）",
          "description": "停止前要求运行测试"
        }
      ]
    }
  ]
}
```

**选项格式：**
- 标签：`{规则名}（当前{已启用|已禁用}）`
- 描述：来自规则消息或模式的简短说明

### 4. 解析用户选择

对于每个选中的规则：
- 从标签中确定当前状态（已启用/已禁用）
- 切换状态：已启用 → 已禁用，已禁用 → 已启用

### 5. 更新规则文件

对于每个要切换的规则：
- 使用 Read 工具读取当前内容
- 使用 Edit 工具将 `enabled: true` 改为 `enabled: false`（或反之）
- 处理带引号和不带引号两种格式

**启用的编辑模式：**
```
old_string: "enabled: false"
new_string: "enabled: true"
```

**禁用的编辑模式：**
```
old_string: "enabled: true"
new_string: "enabled: false"
```

### 6. 确认更改

向用户显示更改内容：

```
## Hookify 规则已更新

**已启用：**
- warn-console-log

**已禁用：**
- warn-dangerous-rm

**未更改：**
- require-tests

更改立即生效——无需重启
```

## 重要说明

- 更改在下一次工具调用时立即生效
- 你也可以直接编辑 .claude/hookify.*.local.md 文件
- 要永久删除规则，请删除其 .local.md 文件
- 使用 `/hookify:list` 查看所有已配置的规则

## 边界情况

**没有规则可配置：**
- 显示消息，提示先使用 `/hookify` 创建规则

**用户未选择任何规则：**
- 告知用户未做任何更改

**文件读写错误：**
- 告知用户具体错误
- 建议手动编辑作为备选方案
