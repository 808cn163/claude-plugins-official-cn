# 示例：危险 rm 命令拦截钩子

此示例展示了一个 PreToolUse 钩子，用于拦截可能删除重要文件或目录的危险 `rm` 命令。

## 钩子配置

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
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
      "name": "dangerous-rm",
      "match": {
        "tool_input.command": "rm\\s+(-rf?|-fr?)\\s+/"
      },
      "action": {
        "type": "block",
        "message": "已阻止危险的 rm 命令。尝试使用递归标志删除根路径或绝对路径可能造成不可挽回的数据丢失。"
      }
    }
  ]
}
```

## 工作原理

1. 每当 Claude 使用 Bash 工具时，钩子就会触发
2. Hookify 检查命令是否包含带有递归标志的 `rm` 命令，并以 `/` 开头
3. 如果匹配，则阻止该命令并向 Claude 返回错误消息
4. Claude 不会执行该命令，并会重新考虑其方案

## 使用场景

- 防止意外删除重要的系统文件
- 为自动化工作流添加安全防护
- 保护生产环境免受危险命令影响
