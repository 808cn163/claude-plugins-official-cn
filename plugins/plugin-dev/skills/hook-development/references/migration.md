# 从基础钩子迁移到高级钩子

本指南展示如何将基础命令钩子迁移为高级提示词钩子，以提升可维护性和灵活性。

## 为什么要迁移？

提示词钩子具有以下优势：

- **自然语言推理**：LLM 能够理解上下文和意图
- **更好地处理边缘情况**：可适应意外场景
- **无需 bash 脚本**：编写和维护更简单
- **更灵活的验证**：无需编码即可处理复杂逻辑

## 迁移示例：Bash 命令验证

### 迁移前（基础命令钩子）

**配置：**
```json
{
  \"PreToolUse\": [
    {
      \"matcher\": \"Bash\",
      \"hooks\": [
        {
          \"type\": \"command\",
          \"command\": \"bash validate-bash.sh\"
        }
      ]
    }
  ]
}
```

**脚本（validate-bash.sh）：**
```bash
#!/bin/bash
input=$(cat)
command=$(echo \"$input\" | jq -r '.tool_input.command')

# 硬编码的验证逻辑
if [[ \"$command\" == *\"rm -rf\"* ]]; then
  echo \"检测到危险命令\" >&2
  exit 2
fi
```

**存在的问题：**
- 仅检查精确的 \"rm -rf\" 模式
- 无法捕获 `rm -fr` 或 `rm -r -f` 等变体
- 遗漏其他危险命令（`dd`、`mkfs` 等）
- 缺乏上下文感知
- 需要 bash 脚本知识

### 迁移后（高级提示词钩子）

**配置：**
```json
{
  \"PreToolUse\": [
    {
      \"matcher\": \"Bash\",
      \"hooks\": [
        {
          \"type\": \"prompt\",
          \"prompt\": \"命令：$TOOL_INPUT.command。检查：1) 破坏性操作（rm -rf、dd、mkfs 等）2) 权限提升（sudo）3) 未经用户同意的网络操作。返回 'approve' 或 'deny' 并附说明。\",
          \"timeout\": 15
        }
      ]
    }
  ]
}
```

**优势：**
- 捕获所有变体和模式
- 理解意图而非仅匹配字面字符串
- 无需脚本文件
- 易于扩展新标准
- 上下文感知决策
- 拒绝时提供自然语言说明

## 迁移示例：文件写入验证

### 迁移前（基础命令钩子）

**配置：**
```json
{
  \"PreToolUse\": [
    {
      \"matcher\": \"Write\",
      \"hooks\": [
        {
          \"type\": \"command\",
          \"command\": \"bash validate-write.sh\"
        }
      ]
    }
  ]
}
```

**脚本（validate-write.sh）：**
```bash
#!/bin/bash
input=$(cat)
file_path=$(echo \"$input\" | jq -r '.tool_input.file_path')

# 检查路径遍历
if [[ \"$file_path\" == *\"..\"* ]]; then
  echo '{\"decision\": \"deny\", \"reason\": \"检测到路径遍历\"}' >&2
  exit 2
fi

# 检查系统路径
if [[ \"$file_path\" == \"/etc/\"* ]] || [[ \"$file_path\" == \"/sys/\"* ]]; then
  echo '{\"decision\": \"deny\", \"reason\": \"系统文件\"}' >&2
  exit 2
fi
```

**存在的问题：**
- 硬编码的路径模式
- 无法理解符号链接
- 遗漏边缘情况（如 `/etc` 与 `/etc/` 的区别）
- 不考虑文件内容

### 迁移后（高级提示词钩子）

**配置：**
```json
{
  \"PreToolUse\": [
    {
      \"matcher\": \"Write|Edit\",
      \"hooks\": [
        {
          \"type\": \"prompt\",
          \"prompt\": \"文件路径：$TOOL_INPUT.file_path。内容预览：$TOOL_INPUT.content（前 200 个字符）。验证：1) 非系统目录（/etc、/sys、/usr）2) 非凭据文件（.env、tokens、secrets）3) 无路径遍历 4) 内容不暴露密钥。返回 'approve' 或 'deny'。\"
        }
      ]
    }
  ]
}
```

**优势：**
- 上下文感知（同时考虑内容）
- 处理符号链接和边缘情况
- 自然理解"系统目录"的含义
- 可检测内容中的密钥
- 易于扩展标准

## 何时保留命令钩子

命令钩子仍有其适用场景：

### 1. 确定性性能检查



**适用场景：** 验证逻辑纯粹是数学或确定性的。

### 2. 外部工具集成



**适用场景：** 与提供是/否答案的外部工具集成。

### 3. 极快速检查（< 50ms）



**适用场景：** 性能要求高且逻辑简单的场景。

## 混合方案

结合两者实现多阶段验证：



命令钩子执行快速确定性检查，提示词钩子处理复杂推理。

## 迁移检查清单

迁移钩子时：

- [ ] 识别命令钩子中的验证逻辑
- [ ] 将硬编码模式转换为自然语言标准
- [ ] 用旧钩子遗漏的边缘情况进行测试
- [ ] 验证 LLM 是否理解原本意图
- [ ] 设置合理的超时时间（提示词钩子通常 15-30 秒）
- [ ] 在 README 中记录新钩子
- [ ] 删除或归档旧脚本文件

## 迁移建议

1. **从单个钩子开始**：不要一次性迁移所有内容
2. **充分测试**：验证提示词钩子能捕获命令钩子覆盖的情况
3. **寻找改进点**：将迁移作为增强验证的机会
4. **保留脚本备份**：归档旧脚本以备参考逻辑
5. **记录原因**：在 README 中说明提示词钩子更优的理由

## 完整迁移示例

### 原始插件结构



### 迁移后



### 更新后的 hooks.json



**结果：** 更简单、更易维护、更强大。

## 常见迁移模式

### 模式：字符串包含 → 自然语言

**迁移前：**


**迁移后：**


### 模式：正则表达式 → 意图描述

**迁移前：**


**迁移后：**


### 模式：多个条件 → 标准列表

**迁移前：**


**迁移后：**


## 总结

迁移到提示词钩子可使插件更易维护、更灵活、更强大。将命令钩子保留用于确定性检查和外部工具集成。
"系统目录"的含义
- 可检测内容中的密钥
- 易于扩展标准

## 何时保留命令钩子

命令钩子仍有其适用场景：

### 1. 确定性性能检查

```bash
#!/bin/bash
# 快速检查文件大小
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
size=$(stat -f%z "$file_path" 2>/dev/null || stat -c%s "$file_path" 2>/dev/null)

if [ "$size" -gt 10000000 ]; then
  echo \'{\'"decision\': \'deny\', \'reason\': \'文件过大\'}\'  >&2
  exit 2
fi
```

**适用场景：** 验证逻辑纯粹是数学或确定性的。

### 2. 外部工具集成

```bash
#!/bin/bash
# 运行安全扫描器
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
scan_result=$(security-scanner "$file_path")

if [ "$?" -ne 0 ]; then
  echo "安全扫描失败：$scan_result" >&2
  exit 2
fi
```

**适用场景：** 与提供是/否答案的外部工具集成。

### 3. 极快速检查（< 50ms）

```bash
#!/bin/bash
# 快速正则检查
command=$(echo "$input" | jq -r '.tool_input.command')

if [[ "$command" =~ ^(ls|pwd|echo)$ ]]; then
  exit 0  # 安全命令
fi
```

**适用场景：** 性能要求高且逻辑简单的场景。

## 混合方案

结合两者实现多阶段验证：

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/quick-check.sh",
          "timeout": 5
        },
        {
          "type": "prompt",
          "prompt": "对 bash 命令进行深度分析：$TOOL_INPUT",
          "timeout": 15
        }
      ]
    }
  ]
}
```

命令钩子执行快速确定性检查，提示词钩子处理复杂推理。

## 迁移检查清单

迁移钩子时：

- [ ] 识别命令钩子中的验证逻辑
- [ ] 将硬编码模式转换为自然语言标准
- [ ] 用旧钩子遗漏的边缘情况进行测试
- [ ] 验证 LLM 是否理解原本意图
- [ ] 设置合理的超时时间（提示词钩子通常 15-30 秒）
- [ ] 在 README 中记录新钩子
- [ ] 删除或归档旧脚本文件

## 迁移建议

1. **从单个钩子开始**：不要一次性迁移所有内容
2. **充分测试**：验证提示词钩子能捕获命令钩子覆盖的情况
3. **寻找改进点**：将迁移作为增强验证的机会
4. **保留脚本备份**：归档旧脚本以备参考逻辑
5. **记录原因**：在 README 中说明提示词钩子更优的理由

## 完整迁移示例

### 原始插件结构

```
my-plugin/
├── .claude-plugin/plugin.json
├── hooks/hooks.json
└── scripts/
    ├── validate-bash.sh
    ├── validate-write.sh
    └── check-tests.sh
```

### 迁移后

```
my-plugin/
├── .claude-plugin/plugin.json
├── hooks/hooks.json      # 现在使用提示词钩子
└── scripts/              # 归档或删除
    └── archive/
        ├── validate-bash.sh
        ├── validate-write.sh
        └── check-tests.sh
```

### 更新后的 hooks.json

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证 bash 命令安全性：破坏性操作、权限提升、网络访问"
        }
      ]
    },
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证文件写入安全性：系统路径、凭据、路径遍历、内容密钥"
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
  ]
}
```

**结果：** 更简单、更易维护、更强大。

## 常见迁移模式

### 模式：字符串包含 → 自然语言

**迁移前：**
```bash
if [[ "$command" == *"sudo"* ]]; then
  echo "权限提升" >&2
  exit 2
fi
```

**迁移后：**
```
"检查权限提升（sudo、su 等）"
```

### 模式：正则表达式 → 意图描述

**迁移前：**
```bash
if [[ "$file" =~ \.(env|secret|key|token)$ ]]; then
  echo "凭据文件" >&2
  exit 2
fi
```

**迁移后：**
```
"验证不是凭据文件（.env、secrets、keys、tokens）"
```

### 模式：多个条件 → 标准列表

**迁移前：**
```bash
if [ condition1 ] || [ condition2 ] || [ condition3 ]; then
  echo "无效" >&2
  exit 2
fi
```

**迁移后：**
```
"检查：1) 条件1 2) 条件2 3) 条件3。任一不满足则拒绝。"
```

## 总结

迁移到提示词钩子可使插件更易维护、更灵活、更强大。将命令钩子保留用于确定性检查和外部工具集成。
- 易于扩展检查标准

## 何时保留命令钩子

命令钩子仍有其适用场景：

### 1. 确定性性能检查

```bash
#!/bin/bash
# 快速检查文件大小
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
size=$(stat -f%z "$file_path" 2>/dev/null || stat -c%s "$file_path" 2>/dev/null)

if [ "$size" -gt 10000000 ]; then
  echo '{"decision": "deny", "reason": "文件过大"}' >&2
  exit 2
fi
```

**使用命令钩子的场景：** 验证是纯数学运算或确定性的。

### 2. 外部工具集成

```bash
#!/bin/bash
# 运行安全扫描工具
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
scan_result=$(security-scanner "$file_path")

if [ "$?" -ne 0 ]; then
  echo "安全扫描失败：$scan_result" >&2
  exit 2
fi
```

**使用命令钩子的场景：** 与提供是/否答案的外部工具集成。

### 3. 极快速检查（< 50ms）

```bash
#!/bin/bash
# 快速正则检查
command=$(echo "$input" | jq -r '.tool_input.command')

if [[ "$command" =~ ^(ls|pwd|echo)$ ]]; then
  exit 0  # 安全命令
fi
```

**使用命令钩子的场景：** 性能要求严苛且逻辑简单。

## 混合方案

结合两者进行多阶段验证：

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "command",
          "command": "bash \${CLAUDE_PLUGIN_ROOT}/scripts/quick-check.sh",
          "timeout": 5
        },
        {
          "type": "prompt",
          "prompt": "深度分析 bash 命令：\$TOOL_INPUT",
          "timeout": 15
        }
      ]
    }
  ]
}
```

命令钩子执行快速确定性检查，提示词钩子负责复杂推理。

## 迁移检查清单

迁移钩子时：

- [ ] 识别命令钩子中的验证逻辑
- [ ] 将硬编码模式转换为自然语言标准
- [ ] 用旧钩子遗漏的边缘情况进行测试
- [ ] 验证 LLM 是否理解意图
- [ ] 设置合适的超时时间（提示词钩子通常为 15-30 秒）
- [ ] 在 README 中记录新钩子
- [ ] 删除或归档旧脚本文件

## 迁移建议

1. **从一个钩子开始**：不要一次迁移所有内容
2. **充分测试**：验证提示词钩子能捕获命令钩子所捕获的问题
3. **寻找改进空间**：将迁移作为增强验证的机会
4. **保留脚本备份**：归档旧脚本，以备参考逻辑时使用
5. **记录原因**：在 README 中说明提示词钩子更优的原因

## 完整迁移示例

### 原始插件结构

```
my-plugin/
├── .claude-plugin/plugin.json
├── hooks/hooks.json
└── scripts/
    ├── validate-bash.sh
    ├── validate-write.sh
    └── check-tests.sh
```

### 迁移后

```
my-plugin/
├── .claude-plugin/plugin.json
├── hooks/hooks.json      # 现在使用提示词钩子
└── scripts/              # 归档或删除
    └── archive/
        ├── validate-bash.sh
        ├── validate-write.sh
        └── check-tests.sh
```

### 更新后的 hooks.json

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证 bash 命令安全性：破坏性操作、权限提升、网络访问"
        }
      ]
    },
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "验证文件写入安全性：系统路径、凭据、路径遍历、内容密钥"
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
          "prompt": "验证代码修改后是否已运行测试"
        }
      ]
    }
  ]
}
```

**结果：** 更简洁、更易维护、更强大。

## 常见迁移模式

### 模式：字符串包含 → 自然语言

**迁移前：**
```bash
if [[ "\$command" == *"sudo"* ]]; then
  echo "权限提升" >&2
  exit 2
fi
```

**迁移后：**
```
"检查权限提升（sudo、su 等）"
```

### 模式：正则表达式 → 意图描述

**迁移前：**
```bash
if [[ "\$file" =~ \.(env|secret|key|token)$ ]]; then
  echo "凭据文件" >&2
  exit 2
fi
```

**迁移后：**
```
"验证不向凭据文件写入（.env、secrets、keys、tokens）"
```

### 模式：多条件 → 标准列表

**迁移前：**
```bash
if [ condition1 ] || [ condition2 ] || [ condition3 ]; then
  echo "无效" >&2
  exit 2
fi
```

**迁移后：**
```
"检查：1) 条件1 2) 条件2 3) 条件3。如有任一不满足则拒绝。"
```

## 总结

迁移到基于提示词的钩子能使插件更易维护、更灵活、更强大。将命令钩子保留用于确定性检查和外部工具集成即可。
