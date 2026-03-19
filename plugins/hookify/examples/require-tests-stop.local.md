# 示例：要求测试（停止）钩子

此示例展示了一个 PreToolUse 钩子，当 Claude 尝试在没有对应测试文件的情况下写入源文件时，会阻止该操作。

## 钩子配置

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write",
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
      "name": "require-tests",
      "match": {
        "tool_input.path": "src/.*\\.ts$"
      },
      "condition": {
        "type": "file_not_exists",
        "path_template": "tests/{basename}.test.ts"
      },
      "action": {
        "type": "block",
        "message": "已阻止写入操作：在 src/ 目录中的 TypeScript 文件必须有对应的测试文件。请先在 tests/{basename}.test.ts 创建测试文件。"
      }
    }
  ]
}
```

## 工作原理

1. 每当 Claude 使用 Write 工具时，钩子就会触发
2. Hookify 检查目标路径是否匹配 `src/` 目录中的 TypeScript 文件
3. 如果匹配，则检查对应的测试文件是否存在
4. 如果测试文件不存在，则阻止写入操作并通知 Claude
5. Claude 必须先创建测试文件，然后才能写入源文件

## 使用场景

- 在开发工作流中强制执行测试驱动开发（TDD）
- 确保所有新的源文件都有对应的测试
- 维护代码库中的测试覆盖率标准
