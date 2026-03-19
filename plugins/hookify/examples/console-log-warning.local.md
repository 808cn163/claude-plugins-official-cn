# 示例：console.log 警告钩子

此示例展示了一个 PreToolUse 钩子，当 Claude 尝试写入包含 `console.log` 语句的代码时，会向 Claude 发出警告。

## 钩子配置

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit|MultiEdit",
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
      "name": "no-console-log",
      "match": {
        "tool_input.content": "console\\.log"
      },
      "action": {
        "type": "warn",
        "message": "检测到 console.log 语句。请考虑使用适当的日志库或在生产代码中移除调试语句。"
      }
    }
  ]
}
```

## 工作原理

1. 每当 Claude 使用 Write、Edit 或 MultiEdit 工具时，钩子就会触发
2. Hookify 检查工具输入内容是否包含 `console.log`
3. 如果匹配，则向 Claude 返回警告消息
4. Claude 收到警告并可以相应调整其方案

## 使用场景

- 在代码审查过程中强制执行编码规范
- 提醒开发者移除调试语句
- 鼓励使用适当的日志实践
