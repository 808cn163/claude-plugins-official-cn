---
description: "根据用户偏好创建插件设置文件"
allowed-tools: ["Write", "AskUserQuestion"]
---

# 创建插件设置

此命令帮助用户创建 `.claude/my-plugin.local.md` 设置文件。

## 步骤

### 第一步：询问用户偏好

使用 AskUserQuestion 收集配置信息：

```json
{
  "questions": [
    {
      "question": "是否为此项目启用插件？",
      "header": "启用插件",
      "multiSelect": false,
      "options": [
        {
          "label": "是",
          "description": "插件将处于激活状态"
        },
        {
          "label": "否",
          "description": "插件将被禁用"
        }
      ]
    },
    {
      "question": "验证模式？",
      "header": "模式",
      "multiSelect": false,
      "options": [
        {
          "label": "严格",
          "description": "最大程度的验证和安全检查"
        },
        {
          "label": "标准",
          "description": "均衡验证（推荐）"
        },
        {
          "label": "宽松",
          "description": "仅最低限度的验证"
        }
      ]
    }
  ]
}
```

### 第二步：解析答案

从 AskUserQuestion 的结果中提取答案：

- answers["0"]：是否启用（是/否）
- answers["1"]：模式（严格/标准/宽松）

### 第三步：创建设置文件

使用 Write 工具创建 `.claude/my-plugin.local.md`：

```markdown
---
enabled: <是则为 true，否则为 false>
validation_mode: <strict、standard 或 lenient>
max_file_size: 1000000
notify_on_errors: true
---

# 插件配置

您的插件已配置为<模式>验证模式。

如需修改设置，请编辑此文件并重启 Claude Code。
```

### 第四步：通知用户

告知用户：
- 设置文件已创建于 `.claude/my-plugin.local.md`
- 当前配置摘要
- 如需手动编辑的方法
- 提醒：更改需重启 Claude Code 才能生效
- 设置文件已加入 gitignore（不会被提交）

## 实现注意事项

写入前始终验证用户输入：
- 检查模式是否有效
- 验证数值字段确为数字
- 确保路径中不含路径穿越攻击尝试
- 对任何自由文本字段进行转义处理
