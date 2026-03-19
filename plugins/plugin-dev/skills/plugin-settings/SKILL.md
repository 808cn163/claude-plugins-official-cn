---
name: plugin-settings
description: 当用户询问「插件设置」、「存储插件配置」、「用户可配置插件」、「.local.md 文件」、「插件状态文件」、「读取 YAML frontmatter」、「按项目配置插件设置」，或希望让插件行为可配置时，应使用此技能。记录了使用 .claude/plugin-name.local.md 模式存储插件特定配置（含 YAML frontmatter 和 markdown 内容）的方法。
version: 0.1.0
---

# Claude Code 插件的设置模式

## 概述

插件可以在项目目录下的 `.claude/plugin-name.local.md` 文件中存储用户可配置的设置和状态。该模式使用 YAML frontmatter 进行结构化配置，使用 markdown 正文存储提示词或附加上下文。

**核心特性：**
- 文件位置：项目根目录下的 `.claude/plugin-name.local.md`
- 结构：YAML frontmatter + markdown 正文
- 用途：按项目的插件配置与状态
- 使用方：hooks、命令和代理均可读取
- 生命周期：由用户管理（不纳入 git，应加入 `.gitignore`）

## 文件结构

### 基础模板

```markdown
---
enabled: true
setting1: value1
setting2: value2
numeric_setting: 42
list_setting: ["item1", "item2"]
---

# 附加上下文

markdown 正文可包含：
- 任务描述
- 附加说明
- 反馈给 Claude 的提示词
- 文档或备注
```

### 示例：插件状态文件

**.claude/my-plugin.local.md：**
```markdown
---
enabled: true
strict_mode: false
max_retries: 3
notification_level: info
coordinator_session: team-leader
---

# 插件配置

此插件已配置为标准验证模式。
如有问题，请联系 @team-lead。
```

## 读取设置文件

### 在 Hooks 中读取（Bash 脚本）

**模式：检查文件是否存在并解析 frontmatter**

```bash
#!/bin/bash
set -euo pipefail

# 定义状态文件路径
STATE_FILE=".claude/my-plugin.local.md"

# 文件不存在时快速退出
if [[ ! -f "$STATE_FILE" ]]; then
  exit 0  # 插件未配置，跳过
fi

# 解析 YAML frontmatter（--- 标记之间的内容）
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$STATE_FILE")

# 提取各字段
ENABLED=$(echo "$FRONTMATTER" | grep '^enabled:' | sed 's/enabled: *//' | sed 's/^"\(.*\)"$/\1/')
STRICT_MODE=$(echo "$FRONTMATTER" | grep '^strict_mode:' | sed 's/strict_mode: *//' | sed 's/^"\(.*\)"$/\1/')

# 检查是否已启用
if [[ "$ENABLED" != "true" ]]; then
  exit 0  # 已禁用
fi

# 在 hook 逻辑中使用配置
if [[ "$STRICT_MODE" == "true" ]]; then
  # 应用严格验证
  # ...
fi
```

完整可用示例见 `examples/read-settings-hook.sh`。

### 在命令中读取

命令可读取设置文件以自定义行为：

```markdown
---
description: 使用插件处理数据
allowed-tools: ["Read", "Bash"]
---

# 处理命令

步骤：
1. 检查 `.claude/my-plugin.local.md` 是否存在设置
2. 使用 Read 工具读取配置
3. 解析 YAML frontmatter 以提取设置
4. 将设置应用于处理逻辑
5. 按配置行为执行
```

### 在代理中读取

代理可在其说明中引用设置：

```markdown
---
name: configured-agent
description: 能够根据项目设置自适应的代理
---

检查 `.claude/my-plugin.local.md` 中的插件设置。
若存在，解析 YAML frontmatter 并根据以下字段调整行为：
- enabled：插件是否启用
- mode：处理模式（strict、standard、lenient）
- 其他配置字段
```

## 解析技术

### 提取 Frontmatter

```bash
# 提取 --- 标记之间的所有内容
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$FILE")
```

### 读取各字段

**字符串字段：**
```bash
VALUE=$(echo "$FRONTMATTER" | grep '^field_name:' | sed 's/field_name: *//' | sed 's/^"\(.*\)"$/\1/')
```

**布尔字段：**
```bash
ENABLED=$(echo "$FRONTMATTER" | grep '^enabled:' | sed 's/enabled: *//')
# 比较：if [[ "$ENABLED" == "true" ]]; then
```

**数值字段：**
```bash
MAX=$(echo "$FRONTMATTER" | grep '^max_value:' | sed 's/max_value: *//')
# 使用：if [[ $MAX -gt 100 ]]; then
```

### 读取 Markdown 正文

提取第二个 `---` 之后的内容：

```bash
# 获取结束 --- 之后的所有内容
BODY=$(awk '/^---$/{i++; next} i>=2' "$FILE")
```

## 常用模式

### 模式一：临时激活的 Hooks

通过设置文件控制 hook 的激活状态：

```bash
#!/bin/bash
STATE_FILE=".claude/security-scan.local.md"

# 未配置时快速退出
if [[ ! -f "$STATE_FILE" ]]; then
  exit 0
fi

# 读取 enabled 标志
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$STATE_FILE")
ENABLED=$(echo "$FRONTMATTER" | grep '^enabled:' | sed 's/enabled: *//')

if [[ "$ENABLED" != "true" ]]; then
  exit 0  # 已禁用
fi

# 运行 hook 逻辑
# ...
```

**使用场景：** 无需编辑 hooks.json（需重启）即可启用/禁用 hooks。

### 模式二：代理状态管理

存储代理特定的状态和配置：

**.claude/multi-agent-swarm.local.md：**
```markdown
---
agent_name: auth-agent
task_number: 3.5
pr_number: 1234
coordinator_session: team-leader
enabled: true
dependencies: ["Task 3.4"]
---

# 任务分配

为 API 实现 JWT 认证。

**成功标准：**
- 认证端点已创建
- 测试通过
- PR 已创建且 CI 绿色
```

在 hooks 中读取以协调代理：

```bash
AGENT_NAME=$(echo "$FRONTMATTER" | grep '^agent_name:' | sed 's/agent_name: *//')
COORDINATOR=$(echo "$FRONTMATTER" | grep '^coordinator_session:' | sed 's/coordinator_session: *//')

# 向协调者发送通知
tmux send-keys -t "$COORDINATOR" "Agent $AGENT_NAME completed task" Enter
```

### 模式三：配置驱动的行为

**.claude/my-plugin.local.md：**
```markdown
---
validation_level: strict
max_file_size: 1000000
allowed_extensions: [".js", ".ts", ".tsx"]
enable_logging: true
---

# 验证配置

此项目已启用严格模式。
所有写入操作均按安全策略进行验证。
```

在 hooks 或命令中使用：

```bash
LEVEL=$(echo "$FRONTMATTER" | grep '^validation_level:' | sed 's/validation_level: *//')

case "$LEVEL" in
  strict)
    # 应用严格验证
    ;;
  standard)
    # 应用标准验证
    ;;
  lenient)
    # 应用宽松验证
    ;;
esac
```

## 创建设置文件

### 通过命令创建

命令可创建设置文件：

```markdown
# 设置命令

步骤：
1. 向用户询问配置偏好
2. 创建包含 YAML frontmatter 的 `.claude/my-plugin.local.md`
3. 根据用户输入设置相应值
4. 告知用户设置已保存
5. 提醒用户重启 Claude Code 以使 hooks 识别新变更
```

### 模板生成

在插件 README 中提供模板：

```markdown
## 配置

在项目中创建 `.claude/my-plugin.local.md`：

\`\`\`markdown
---
enabled: true
mode: standard
max_retries: 3
---

# 插件配置

您的设置已生效。
\`\`\`

创建或编辑后，重启 Claude Code 以使更改生效。
```

## 最佳实践

### 文件命名

✅ **应该：**
- 使用 `.claude/plugin-name.local.md` 格式
- 与插件名称完全匹配
- 用户本地文件使用 `.local.md` 后缀

❌ **不应该：**
- 使用其他目录（非 `.claude/`）
- 命名不一致
- 使用不带 `.local` 的 `.md`（可能被提交）

### Gitignore

始终添加到 `.gitignore`：

```gitignore
.claude/*.local.md
.claude/*.local.json
```

在插件 README 中说明此要求。

### 默认值

当设置文件不存在时提供合理的默认值：

```bash
if [[ ! -f "$STATE_FILE" ]]; then
  # 使用默认值
  ENABLED=true
  MODE=standard
else
  # 从文件读取
  # ...
fi
```

### 验证

验证设置值的有效性：

```bash
MAX=$(echo "$FRONTMATTER" | grep '^max_value:' | sed 's/max_value: *//')

# 验证数值范围
if ! [[ "$MAX" =~ ^[0-9]+$ ]] || [[ $MAX -lt 1 ]] || [[ $MAX -gt 100 ]]; then
  echo "⚠️  设置中 max_value 无效（必须为 1-100）" >&2
  MAX=10  # 使用默认值
fi
```

### 重启要求

**重要：** 设置更改需要重启 Claude Code。

在 README 中说明：

```markdown
## 修改设置

编辑 `.claude/my-plugin.local.md` 后：
1. 保存文件
2. 退出 Claude Code
3. 重启：`claude` 或 `cc`
4. 新设置将被加载
```

Hooks 无法在会话内热重载。

## 安全注意事项

### 对用户输入进行转义

从用户输入写入设置文件时：

```bash
# 对用户输入中的引号进行转义
SAFE_VALUE=$(echo "$USER_INPUT" | sed 's/"/\\"/g')

# 写入文件
cat > "$STATE_FILE" <<EOF
---
user_setting: "$SAFE_VALUE"
---
EOF
```

### 验证文件路径

如果设置中包含文件路径：

```bash
FILE_PATH=$(echo "$FRONTMATTER" | grep '^data_file:' | sed 's/data_file: *//')

# 检查路径穿越攻击
if [[ "$FILE_PATH" == *".."* ]]; then
  echo "⚠️  设置中路径无效（路径穿越）" >&2
  exit 2
fi
```

### 权限

设置文件应满足：
- 仅当前用户可读（`chmod 600`）
- 不提交到 git
- 不在用户间共享

## 真实案例

### multi-agent-swarm