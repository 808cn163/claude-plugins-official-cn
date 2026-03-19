# 常用钩子模式

本参考文档提供实现 Claude Code 钩子的常用成熟模式，可将这些模式作为典型场景的实现起点。

## 模式 1：安全验证

使用基于提示词的钩子阻止危险文件写入：

```json
{
  "PreToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "文件路径：$TOOL_INPUT.file_path。验证：1) 不在 /etc 或系统目录中 2) 不是 .env 或凭据文件 3) 路径不含 '..' 遍历符。返回 'approve' 或 'deny'。"
        }
      ]
    }
  ]
}
```

**适用场景：** 防止向敏感文件或系统目录写入。

## 模式 2：测试强制执行

确保在停止前运行测试：

```json
{
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "查阅会话记录。如果代码有修改（使用了 Write/Edit 工具），验证是否已执行测试。如未运行测试，以'代码修改后必须运行测试'为由进行拦截。"
        }
      ]
    }
  ]
}
```

**适用场景：** 强制执行质量标准，防止工作不完整。

## 模式 3：上下文加载

在会话开始时加载项目特定上下文：

```json
{
  "SessionStart": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/load-context.sh"
        }
      ]
    }
  ]
}
```

**示例脚本（load-context.sh）：**
```bash
#!/bin/bash
cd "$CLAUDE_PROJECT_DIR" || exit 1

# 检测项目类型
if [ -f "package.json" ]; then
  echo "检测到 Node.js 项目"
  echo "export PROJECT_TYPE=nodejs" >> "$CLAUDE_ENV_FILE"
elif [ -f "Cargo.toml" ]; then
  echo "检测到 Rust 项目"
  echo "export PROJECT_TYPE=rust" >> "$CLAUDE_ENV_FILE"
fi
```

**适用场景：** 自动检测并配置项目特定设置。

## 模式 4：通知日志记录

记录所有通知以供审计或分析：

```json
{
  "Notification": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/log-notification.sh"
        }
      ]
    }
  ]
}
```

**适用场景：** 追踪用户通知，或与外部日志系统集成。

## 模式 5：MCP 工具监控

监控并验证 MCP 工具的使用：

```json
{
  "PreToolUse": [
    {
      "matcher": "mcp__.*__delete.*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "检测到删除操作。验证：此删除是否为有意为之？是否可以撤销？是否有备份？仅在安全时返回 'approve'。"
        }
      ]
    }
  ]
}
```

**适用场景：** 防范破坏性 MCP 操作。

## 模式 6：构建验证

确保代码修改后项目能正常构建：

```json
{
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "检查代码是否有修改。如果使用了 Write/Edit 工具，验证项目是否已构建（npm run build、cargo build 等）。如未构建，进行拦截并要求执行构建。"
        }
      ]
    }
  ]
}
```

**适用场景：** 在提交或停止工作前捕获构建错误。

## 模式 7：权限确认

在危险操作前询问用户确认：

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "命令：$TOOL_INPUT.command。如果命令包含 'rm'、'delete'、'drop' 或其他破坏性操作，返回 'ask' 以请求用户确认。否则返回 'approve'。"
        }
      ]
    }
  ]
}
```

**适用场景：** 对可能具有破坏性的命令进行用户确认。

## 模式 8：代码质量检查

在文件编辑后运行代码检查工具或格式化工具：

```json
{
  "PostToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/check-quality.sh"
        }
      ]
    }
  ]
}
```

**示例脚本（check-quality.sh）：**
```bash
#!/bin/bash
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path')

# 如适用，运行代码检查工具
if [[ "$file_path" == *.js ]] || [[ "$file_path" == *.ts ]]; then
  npx eslint "$file_path" 2>&1 || true
fi
```

**适用场景：** 自动执行代码质量标准。

## 模式组合

组合多种模式实现全面防护：

```json
{
  "PreToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证文件写入安全性"
        }
      ]
    },
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证 bash 命令安全性"
        }
      ]
    }
  ],
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证测试已运行且构建成功"
        }
      ]
    }
  ],
  "SessionStart": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/load-context.sh"
        }
      ]
    }
  ]
}
```

这提供了多层次防护与自动化。

## 模式 9：临时激活钩子

创建仅在通过标志文件显式启用时才运行的钩子：

```bash
#!/bin/bash
# 仅在标志文件存在时激活钩子
FLAG_FILE="$CLAUDE_PROJECT_DIR/.enable-security-scan"

if [ ! -f "$FLAG_FILE" ]; then
  # 禁用时快速退出
  exit 0
fi

# 标志文件存在，执行验证
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path')

# 运行安全扫描
security-scanner "$file_path"
```

**激活方式：**
```bash
# 启用钩子
touch .enable-security-scan

# 禁用钩子
rm .enable-security-scan
```

**适用场景：**
- 临时调试钩子
- 开发功能开关
- 可选择加入的项目特定验证
- 仅在需要时执行的性能密集型检查

**注意：** 创建或删除标志文件后，必须重启 Claude Code 才能使钩子识别变更。

## 模式 10：配置驱动钩子

使用 JSON 配置文件控制钩子行为：

```bash
#!/bin/bash
CONFIG_FILE="$CLAUDE_PROJECT_DIR/.claude/my-plugin.local.json"

# 读取配置
if [ -f "$CONFIG_FILE" ]; then
  strict_mode=$(jq -r '.strictMode // false' "$CONFIG_FILE")
  max_file_size=$(jq -r '.maxFileSize // 1000000' "$CONFIG_FILE")
else
  # 使用默认值
  strict_mode=false
  max_file_size=1000000
fi

# 非严格模式时跳过
if [ "$strict_mode" != "true" ]; then
  exit 0
fi

# 应用配置的限制
input=$(cat)
file_size=$(echo "$input" | jq -r '.tool_input.content | length')

if [ "$file_size" -gt "$max_file_size" ]; then
  echo '{"decision": "deny", "reason": "文件超出配置的大小限制"}' >&2
  exit 2
fi
```

**配置文件（.claude/my-plugin.local.json）：**
```json
{
  "strictMode": true,
  "maxFileSize": 500000,
  "allowedPaths": ["/tmp", "/home/user/projects"]
}
```

**适用场景：**
- 用户可配置的钩子行为
- 每个项目的独立设置
- 团队特定规则
- 动态验证标准
