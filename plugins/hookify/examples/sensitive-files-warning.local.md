# 示例：敏感文件警告钩子

此示例展示了一个 PreToolUse 钩子，当 Claude 尝试读取或修改敏感文件（如环境文件或密钥文件）时，会发出警告。

## 钩子配置

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Read|Write|Edit|MultiEdit",
        "hooks": [
          {
            "type": "command",
            "command": "hookify"
          }
        ]
      }
    ]
  }
}
```

## Hookify 配置

```json
{
  "rules": [
    {
      "name": "sensitive-files-warning",
      "match": {
        "tool_input.path": "(\\.env|\\.env\\..*|.*\\.pem|.*\\.key|.*\\.secret)$"
      },
      "action": {
        "type": "warn",
        "message": "警告：您正在访问敏感文件。请确保不要在日志中泄露机密信息、不要将此文件提交到版本控制系统，并在完成后妥善处理任何凭据。"
      }
    }
  ]
}
```

## 工作原理

1. 每当 Claude 使用 Read、Write、Edit 或 MultiEdit 工具时，钩子就会触发
2. Hookify 检查目标路径是否匹配常见的敏感文件模式
3. 如果匹配，则向 Claude 返回警告消息
4. Claude 收到警告并可以谨慎处理该文件

## 使用场景

- 防止意外泄露密钥或凭据
- 提醒开发者注意安全最佳实践
- 为敏感操作增加额外的安全意识层
