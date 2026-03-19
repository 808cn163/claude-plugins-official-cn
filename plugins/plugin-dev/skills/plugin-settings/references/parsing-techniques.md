# 设置文件解析技术

在 bash 脚本中解析 `.claude/plugin-name.local.md` 文件的完整指南。

## 文件结构

设置文件使用带 YAML frontmatter 的 markdown：

```markdown
---
field1: value1
field2: "带空格的值"
numeric_field: 42
boolean_field: true
list_field: ["item1", "item2", "item3"]
---

# Markdown 内容

这段正文内容可以单独提取。
可用于提示词、文档或附加上下文。
```

## 解析 Frontmatter

### 提取 Frontmatter 块

```bash
#!/bin/bash
FILE=".claude/my-plugin.local.md"

# 提取 --- 标记之间的所有内容（不含标记本身）
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$FILE")
```

**工作原理：**
- `sed -n` — 禁止自动打印
- `/^---$/,/^---$/` — 从第一个 `---` 到第二个 `---` 的范围
- `{ /^---$/d; p; }` — 删除 `---` 行，打印其余内容

### 提取各字段

**字符串字段：**
```bash
# 简单值
VALUE=$(echo "$FRONTMATTER" | grep '^field_name:' | sed 's/field_name: *//')

# 带引号的值（去除外围引号）
VALUE=$(echo "$FRONTMATTER" | grep '^field_name:' | sed 's/field_name: *//' | sed 's/^"\(.*\)"$/\1/')
```

**布尔字段：**
```bash
ENABLED=$(echo "$FRONTMATTER" | grep '^enabled:' | sed 's/enabled: *//')

# 在条件中使用
if [[ "$ENABLED" == "true" ]]; then
  # 已启用
fi
```

**数值字段：**
```bash
MAX=$(echo "$FRONTMATTER" | grep '^max_value:' | sed 's/max_value: *//')

# 验证是否为数字
if [[ "$MAX" =~ ^[0-9]+$ ]]; then
  # 用于数值比较
  if [[ $MAX -gt 100 ]]; then
    # 超出范围
  fi
fi
```

**列表字段（简单处理）：**
```bash
# YAML: list: ["item1", "item2", "item3"]
LIST=$(echo "$FRONTMATTER" | grep '^list:' | sed 's/list: *//')
# 结果: ["item1", "item2", "item3"]

# 简单检查：
if [[ "$LIST" == *"item1"* ]]; then
  # 列表包含 item1
fi
```

**列表字段（使用 jq 正确解析）：**
```bash
# 正确处理列表需要 yq 或转换为 JSON
# 需要安装 yq（brew install yq）

# 将列表提取为 JSON 数组
LIST=$(echo "$FRONTMATTER" | yq -o json '.list' 2>/dev/null)

# 遍历条目
echo "$LIST" | jq -r '.[]' | while read -r item; do
  echo "正在处理：$item"
done
```

## 解析 Markdown 正文

### 提取正文内容

```bash
#!/bin/bash
FILE=".claude/my-plugin.local.md"

# 提取结束 --- 之后的所有内容
# 计数 --- 标记：第一个为开始，第二个为结束，之后的为正文
BODY=$(awk '/^---$/{i++; next} i>=2' "$FILE")
```

**工作原理：**
- `/^---$/` — 匹配 `---` 行
- `{i++; next}` — 递增计数器并跳过该 `---` 行
- `i>=2` — 打印第二个 `---` 之后的所有行

**边界情况处理：** 即使 markdown 正文中包含 `---`，也能正确工作，因为我们只计数开头的前两个 `---`。

### 将正文用作提示词

```bash
# 提取正文
PROMPT=$(awk '/^---$/{i++; next} i>=2' "$RALPH_STATE_FILE")

# 反馈给 Claude
echo '{"decision": "block", "reason": "'"$PROMPT"'"}' | jq .
```

**重要：** 对含用户内容的 JSON 构造，应使用 `jq -n --arg` 以确保安全：

```bash
PROMPT=$(awk '/^---$/{i++; next} i>=2' "$FILE")

# 安全的 JSON 构造
jq -n --arg prompt "$PROMPT" '{
  "decision": "block",
  "reason": $prompt
}'
```

## 常用解析模式

### 模式：带默认值的字段

```bash
VALUE=$(echo "$FRONTMATTER" | grep '^field:' | sed 's/field: *//' | sed 's/^"\(.*\)"$/\1/')

# 为空时使用默认值
if [[ -z "$VALUE" ]]; then
  VALUE="default_value"
fi
```

### 模式：可选字段

```bash
OPTIONAL=$(echo "$FRONTMATTER" | grep '^optional_field:' | sed 's/optional_field: *//' | sed 's/^"\(.*\)"$/\1/')

# 仅在存在时使用
if [[ -n "$OPTIONAL" ]] && [[ "$OPTIONAL" != "null" ]]; then
  # 字段已设置，使用它
  echo "可选字段：$OPTIONAL"
fi
```

### 模式：一次性解析多个字段

```bash
# 一次遍历解析所有字段
while IFS=': ' read -r key value; do
  # 若存在则去除引号
  value=$(echo "$value" | sed 's/^"\(.*\)"$/\1/')

  case "$key" in
    enabled)
      ENABLED="$value"
      ;;
    mode)
      MODE="$value"
      ;;
    max_size)
      MAX_SIZE="$value"
      ;;
  esac
done <<< "$FRONTMATTER"
```

## 更新设置文件

### 原子更新

始终使用临时文件 + 原子移动以防止文件损坏：

```bash
#!/bin/bash
FILE=".claude/my-plugin.local.md"
NEW_VALUE="updated_value"

# 创建临时文件
TEMP_FILE="${FILE}.tmp.$$"

# 使用 sed 更新字段
sed "s/^field_name: .*/field_name: $NEW_VALUE/" "$FILE" > "$TEMP_FILE"

# 原子替换
mv "$TEMP_FILE" "$FILE"
```

### 更新单个字段

```bash
# 递增迭代计数器
CURRENT=$(echo "$FRONTMATTER" | grep '^iteration:' | sed 's/iteration: *//')
NEXT=$((CURRENT + 1))

# 更新文件
TEMP_FILE="${FILE}.tmp.$$"
sed "s/^iteration: .*/iteration: $NEXT/" "$FILE" > "$TEMP_FILE"
mv "$TEMP_FILE" "$FILE"
```

### 同时更新多个字段

```bash
# 一次更新多个字段
TEMP_FILE="${FILE}.tmp.$$"

sed -e "s/^iteration: .*/iteration: $NEXT_ITERATION/" \
    -e "s/^pr_number: .*/pr_number: $PR_NUMBER/" \
    -e "s/^status: .*/status: $NEW_STATUS/" \
    "$FILE" > "$TEMP_FILE"

mv "$TEMP_FILE" "$FILE"
```

## 验证技术

### 验证文件存在且可读

```bash
FILE=".claude/my-plugin.local.md"

if [[ ! -f "$FILE" ]]; then
  echo "设置文件未找到" >&2
  exit 1
fi

if [[ ! -r "$FILE" ]]; then
  echo "设置文件不可读" >&2
  exit 1
fi
```

### 验证 Frontmatter 结构

```bash
# 计算 --- 标记数量（开头应恰好有 2 个）
MARKER_COUNT=$(grep -c '^---$' "$FILE" 2>/dev/null || echo "0")

if [[ $MARKER_COUNT -lt 2 ]]; then
  echo "设置文件无效：缺少 frontmatter 标记" >&2
  exit 1
fi
```

### 验证字段值

```bash
MODE=$(echo "$FRONTMATTER" | grep '^mode:' | sed 's/mode: *//')

case "$MODE" in
  strict|standard|lenient)
    # 有效模式
    ;;
  *)
    echo "无效模式：$MODE（必须为 strict、standard 或 lenient）" >&2
    exit 1
    ;;
esac
```

### 验证数值范围

```bash
MAX_SIZE=$(echo "$FRONTMATTER" | grep '^max_size:' | sed 's/max_size: *//')

if ! [[ "$MAX_SIZE" =~ ^[0-9]+$ ]]; then
  echo "max_size 必须为数字" >&2
  exit 1
fi

if [[ $MAX_SIZE -lt 1 ]] || [[ $MAX_SIZE -gt 10000000 ]]; then
  echo "max_size 超出范围（1-10000000）" >&2
  exit 1
fi
```

## 边界情况与注意事项

### 值中的引号

YAML 允许带引号和不带引号的字符串：

```yaml
# 以下均等价：
field1: value
field2: "value"
field3: 'value'
```

**同时处理两种情况：**
```bash
# 若存在则去除外围引号
VALUE=$(echo "$FRONTMATTER" | grep '^field:' | sed 's/field: *//' | sed 's/^"\(.*\)"$/\1/' | sed "s/^'\\(.*\\)'$/\\1/")
```

### Markdown 正文中的 ---

即使 markdown 正文中包含 `---`，解析仍然正确，因为我们只匹配开头的前两个：

```markdown
---
field: value
---

# 标题

这里的 --- 不会被误认为 frontmatter 结束符。
```

## 总结

在 bash 中解析 `.claude/plugin-name.local.md` 文件时：

1. **使用 awk 提取 frontmatter**：可靠处理 `---` 分隔符
2. **用 grep + sed 读取字段**：简单有效
3. **始终提供默认值**：`${VAR:-default}`
4. **验证类型和范围**：数字、布尔、枚举
5. **原子写入**：避免文件损坏
6. **处理特殊字符**：引号、空格、Unicode

遵循这些技术，确保设置解析的健壮性和可靠性。