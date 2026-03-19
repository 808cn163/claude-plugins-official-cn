# 命令测试策略

在部署和发布前全面测试斜杠命令的策略。

## 概述

测试命令可确保其正常运行、处理边缘场景并提供良好的用户体验。系统性的测试方法能及早发现问题，增强对命令可靠性的信心。

## 测试层级

### 第一级：语法和结构验证

**测试内容：**
- YAML frontmatter 语法
- Markdown 格式
- 文件位置和命名

**测试方法：**

```bash
# 验证 YAML frontmatter
head -n 20 .claude/commands/my-command.md | grep -A 10 "^---"

# 检查 frontmatter 结束标记
head -n 20 .claude/commands/my-command.md | grep -c "^---" # 应为 2

# 确认文件有 .md 扩展名
ls .claude/commands/*.md

# 检查文件是否在正确位置
test -f .claude/commands/my-command.md && echo "已找到" || echo "缺失"
```

**自动化验证脚本：**

```bash
#!/bin/bash
# validate-command.sh

COMMAND_FILE="$1"

if [ ! -f "$COMMAND_FILE" ]; then
  echo "错误：找不到文件：$COMMAND_FILE"
  exit 1
fi

# 检查 .md 扩展名
if [[ ! "$COMMAND_FILE" =~ \.md$ ]]; then
  echo "错误：文件必须有 .md 扩展名"
  exit 1
fi

# 如果存在则验证 YAML frontmatter
if head -n 1 "$COMMAND_FILE" | grep -q "^---"; then
  # 统计 frontmatter 标记数量
  MARKERS=$(head -n 50 "$COMMAND_FILE" | grep -c "^---")
  if [ "$MARKERS" -ne 2 ]; then
    echo "错误：YAML frontmatter 无效（需要恰好 2 个 '---' 标记）"
    exit 1
  fi
  echo "✓ YAML frontmatter 语法有效"
fi

# 检查空文件
if [ ! -s "$COMMAND_FILE" ]; then
  echo "错误：文件为空"
  exit 1
fi

echo "✓ 命令文件结构有效"
```

### 第二级：Frontmatter 字段验证

**测试内容：**
- 字段类型是否正确
- 值是否在有效范围内
- 必填字段是否存在（如有）

**验证脚本：**

```bash
#!/bin/bash
# validate-frontmatter.sh

COMMAND_FILE="$1"

# 提取 YAML frontmatter
FRONTMATTER=$(sed -n '/^---$/,/^---$/p' "$COMMAND_FILE" | sed '1d;$d')

if [ -z "$FRONTMATTER" ]; then
  echo "无需验证 frontmatter"
  exit 0
fi

# 检查 'model' 字段（如存在）
if echo "$FRONTMATTER" | grep -q "^model:"; then
  MODEL=$(echo "$FRONTMATTER" | grep "^model:" | cut -d: -f2 | tr -d ' ')
  if ! echo "sonnet opus haiku" | grep -qw "$MODEL"; then
    echo "错误：无效的模型 '$MODEL'（必须为 sonnet、opus 或 haiku）"
    exit 1
  fi
  echo "✓ model 字段有效：$MODEL"
fi

# 检查 'allowed-tools' 字段格式
if echo "$FRONTMATTER" | grep -q "^allowed-tools:"; then
  echo "✓ allowed-tools 字段存在"
  # 此处可添加更复杂的验证逻辑
fi

# 检查 'description' 长度
if echo "$FRONTMATTER" | grep -q "^description:"; then
  DESC=$(echo "$FRONTMATTER" | grep "^description:" | cut -d: -f2-)
  LENGTH=${#DESC}
  if [ "$LENGTH" -gt 80 ]; then
    echo "警告：description 长度为 $LENGTH（建议 < 60 个字符）"
  else
    echo "✓ description 长度可接受：$LENGTH 个字符"
  fi
fi

echo "✓ Frontmatter 字段有效"
```

### 第三级：手动命令调用

**测试内容：**
- 命令出现在 `/help` 中
- 命令执行无错误
- 输出符合预期

**测试步骤：**

```bash
# 1. 启动 Claude Code
claude --debug

# 2. 检查命令是否出现在帮助中
> /help
# 在列表中查找你的命令

# 3. 无参数调用命令
> /my-command
# 检查是否有合理的错误或行为

# 4. 使用有效参数调用
> /my-command arg1 arg2
# 验证预期行为

# 5. 检查调试日志
tail -f ~/.claude/debug-logs/latest
# 查找错误或警告
```

### 第四级：参数测试

**测试内容：**
- 位置参数是否正常工作（$1、$2 等）
- $ARGUMENTS 是否捕获所有参数
- 缺少参数时是否优雅处理
- 无效参数是否被检测

**测试矩阵：**

| 测试用例 | 命令 | 预期结果 |
|----------|------|----------|
| 无参数 | `/cmd` | 优雅处理或有用提示 |
| 一个参数 | `/cmd arg1` | $1 正确替换 |
| 两个参数 | `/cmd arg1 arg2` | $1 和 $2 均正确替换 |
| 额外参数 | `/cmd a b c d` | 全部捕获或适当忽略多余参数 |
| 特殊字符 | `/cmd "带空格的参数"` | 引号正确处理 |
| 空参数 | `/cmd ""` | 空字符串正确处理 |

**测试脚本：**

```bash
#!/bin/bash
# test-command-arguments.sh

COMMAND="$1"

echo "测试 /$COMMAND 的参数处理"
echo

echo "测试 1：无参数"
echo "  命令：/$COMMAND"
echo "  预期：[描述预期行为]"
echo "  需要手动测试"
echo

echo "测试 2：单个参数"
echo "  命令：/$COMMAND test-value"
echo "  预期：'test-value' 出现在输出中"
echo "  需要手动测试"
echo

echo "测试 3：多个参数"
echo "  命令：/$COMMAND arg1 arg2 arg3"
echo "  预期：所有参数被适当使用"
echo "  需要手动测试"
echo

echo "测试 4：特殊字符"
echo "  命令：/$COMMAND \"带空格的值\""
echo "  预期：整个短语被捕获"
echo "  需要手动测试"
```

### 第五级：文件引用测试

**测试内容：**
- @ 语法是否加载文件内容
- 不存在的文件是否被优雅处理
- 大文件是否被适当处理
- 多个文件引用是否正常工作

**测试步骤：**

```bash
# 创建测试文件
echo "测试内容" > /tmp/test-file.txt
echo "第二个文件" > /tmp/test-file-2.txt

# 测试单个文件引用
> /my-command /tmp/test-file.txt
# 验证文件内容被读取

# 测试不存在的文件
> /my-command /tmp/nonexistent.txt
# 验证优雅的错误处理

# 测试多个文件
> /my-command /tmp/test-file.txt /tmp/test-file-2.txt
# 验证两个文件均被处理

# 测试大文件
dd if=/dev/zero of=/tmp/large-file.bin bs=1M count=100
> /my-command /tmp/large-file.bin
# 验证合理的行为（可能截断或警告）

# 清理
rm /tmp/test-file*.txt /tmp/large-file.bin
```

### 第六级：Bash 执行测试

**测试内容：**
- !` 命令是否正确执行
- 命令输出是否包含在提示中
- 命令失败是否被处理
- 安全性：是否只有允许的命令才能运行

**测试步骤：**

```bash
# 创建带 bash 执行的测试命令
cat > .claude/commands/test-bash.md << 'EOF'
---
description: 测试 bash 执行
allowed-tools: Bash(echo:*), Bash(date:*)
---

当前日期：!`date`
测试输出：!`echo "来自 bash 的问候"`

分析以上输出...
EOF

# 在 Claude Code 中测试
> /test-bash
# 验证：
# 1. 日期正确显示
# 2. echo 输出显示
# 3. 调试日志无错误

# 测试不允许的命令（应失败或被阻止）
cat > .claude/commands/test-forbidden.md << 'EOF'
---
description: 测试禁止的命令
allowed-tools: Bash(echo:*)
---

尝试禁止的命令：!`ls -la /`
EOF

> /test-forbidden
# 验证：权限被拒绝或返回适当错误
```

### 第七级：集成测试

**测试内容：**
- 命令是否与其他插件组件协同工作
- 命令之间是否正确交互
- 跨调用的状态管理是否正常
- 工作流命令是否按序执行

**测试场景：**

**场景一：命令 + Hook 集成**

```bash
# 准备：触发 hook 的命令
# 测试：调用命令，验证 hook 是否执行

# 命令：.claude/commands/risky-operation.md
# Hook：在操作前验证的 PreToolUse

> /risky-operation
# 验证：hook 执行并在命令完成前进行验证
```

**场景二：命令序列**

```bash
# 准备：多命令工作流
> /workflow-init
# 验证：状态文件已创建

> /workflow-step2
# 验证：状态文件被读取，第二步执行

> /workflow-complete
# 验证：状态文件已清理
```

**场景三：命令 + MCP 集成**

```bash
# 准备：使用 MCP 工具的命令
# 测试：验证 MCP 服务器是否可访问

> /mcp-command
# 验证：
# 1. MCP 服务器已启动（如为 stdio 类型）
# 2. 工具调用成功
# 3. 结果包含在输出中
```

## 自动化测试方法

### 命令测试套件

创建测试套件脚本：

```bash
#!/bin/bash
# test-commands.sh - 命令测试套件

TEST_DIR=".claude/commands"
FAILED_TESTS=0

echo "命令测试套件"
echo "=================="
echo

for cmd_file in "$TEST_DIR"/*.md; do
  cmd_name=$(basename "$cmd_file" .md)
  echo "测试：$cmd_name"

  # 验证结构
  if ./validate-command.sh "$cmd_file"; then
    echo "  ✓ 结构有效"
  else
    echo "  ✗ 结构无效"
    ((FAILED_TESTS++))
  fi

  # 验证 frontmatter
  if ./validate-frontmatter.sh "$cmd_file"; then
    echo "  ✓ Frontmatter 有效"
  else
    echo "  ✗ Frontmatter 无效"
    ((FAILED_TESTS++))
  fi

  echo
done

echo "=================="
echo "测试完成"
echo "失败：$FAILED_TESTS"

exit $FAILED_TESTS
```

### 提交前 Hook

提交前验证命令：

```bash
#!/bin/bash
# .git/hooks/pre-commit

echo "正在验证命令..."

COMMANDS_CHANGED=$(git diff --cached --name-only | grep "\.claude/commands/.*\.md")

if [ -z "$COMMANDS_CHANGED" ]; then
  echo "没有命令发生变更"
  exit 0
fi

for cmd in $COMMANDS_CHANGED; do
  echo "检查：$cmd"

  if ! ./scripts/validate-command.sh "$cmd"; then
    echo "错误：命令验证失败：$cmd"
    exit 1
  fi
done

echo "✓ 所有命令有效"
```

### 持续测试

在 CI/CD 中测试命令：

```yaml
# .github/workflows/test-commands.yml
name: 测试命令

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: 验证命令结构
        run: |
          for cmd in .claude/commands/*.md; do
            echo "测试：$cmd"
            ./scripts/validate-command.sh "$cmd"
          done

      - name: 验证 frontmatter
        run: |
          for cmd in .claude/commands/*.md; do
            ./scripts/validate-frontmatter.sh "$cmd"
          done

      - name: 检查 TODO 注释
        run: |
          if grep -r "TODO" .claude/commands/; then
            echo "错误：命令中存在 TODO"
            exit 1
          fi
```

## 边缘场景测试

### 测试边缘场景

**空参数：**
```bash
> /cmd ""
> /cmd '' ''
```

**特殊字符：**
```bash
> /cmd "带空格的参数"
> /cmd arg-with-dashes
> /cmd arg_with_underscores
> /cmd arg/with/slashes
> /cmd 'arg with "quotes"'
```

**超长参数：**
```bash
> /cmd $(python -c "print('a' * 10000)")
```

**特殊文件路径：**
```bash
> /cmd ./file
> /cmd ../file
> /cmd ~/file
> /cmd "/path with spaces/file"
```

**Bash 命令边缘场景：**
```markdown
# 可能失败的命令
!`exit 1`
!`false`
!`command-that-does-not-exist`

# 特殊输出的命令
!`echo ""`
!`cat /dev/null`
!`yes | head -n 1000000`
```

## 性能测试

### 响应时间测试

```bash
#!/bin/bash
# test-command-performance.sh

COMMAND="$1"

echo "测试 /$COMMAND 的性能"
echo

for i in {1..5}; do
  echo "第 $i 次运行："
  START=$(date +%s%N)

  # 调用命令（手动步骤——记录时间）
  echo "  调用：/$COMMAND"
  echo "  开始时间：$START"
  echo "  （请手动记录结束时间）"
  echo
done

echo "分析结果："
echo "  - 平均响应时间"
echo "  - 方差"
echo "  - 可接受阈值：快速命令 < 3 秒"
```

### 资源使用测试

```bash
# 在命令执行期间监控 Claude Code
# 终端 1：
claude --debug

# 终端 2：
watch -n 1 'ps aux | grep claude'

# 执行命令并观察：
# - 内存使用
# - CPU 使用
# - 进程数量
```

## 用户体验测试

### 可用性检查清单

- [ ] 命令名称直观易懂
- [ ] `/help` 中的描述清晰
- [ ] 参数文档完善
- [ ] 错误消息有帮助
- [ ] 输出格式易于阅读
- [ ] 长时间运行的命令显示进度
- [ ] 结果具有可操作性
- [ ] 边缘场景有良好的用户体验

### 用户验收测试

招募测试人员：

```markdown
# 测试人员指南

## 命令：/my-new-command

### 测试场景

1. **基本用法：**
   - 运行：`/my-new-command`
   - 预期：[描述]
   - 清晰度评分：1-5

2. **带参数：**
   - 运行：`/my-new-command arg1 arg2`
   - 预期：[描述]
   - 实用性评分：1-5

3. **错误场景：**
   - 运行：`/my-new-command invalid-input`
   - 预期：有帮助的错误消息
   - 错误消息评分：1-5

### 反馈问题

1. 命令易于理解吗？
2. 输出是否符合预期？
3. 你会改变什么？
4. 你会定期使用这个命令吗？
```

## 测试检查清单

发布命令前：

### 结构
- [ ] 文件在正确位置
- [ ] 有正确的 .md 扩展名
- [ ] YAML frontmatter 有效（如存在）
- [ ] Markdown 语法正确

### 功能性
- [ ] 命令出现在 `/help` 中
- [ ] 描述清晰
- [ ] 命令执行无错误
- [ ] 参数按预期工作
- [ ] 文件引用正常工作
- [ ] Bash 执行正常工作（如使用）

### 边缘场景
- [ ] 缺少参数时优雅处理
- [ ] 无效参数被检测
- [ ] 不存在的文件被优雅处理
- [ ] 特殊字符正常工作
- [ ] 长输入被正确处理

### 集成
- [ ] 与其他命令协同工作
- [ ] 与 hook 协同工作（如适用）
- [ ] 与 MCP 协同工作（如适用）
- [ ] 状态管理正常工作

### 质量
- [ ] 性能可接受
- [ ] 无安全问题
- [ ] 错误消息有帮助
- [ ] 输出格式良好
- [ ] 文档完整

### 发布
- [ ] 经过他人测试
- [ ] 反馈已整合
- [ ] README 已更新
- [ ] 提供了示例

## 调试失败的测试

### 常见问题与解决方案

**问题：命令未出现在 /help 中**

```bash
# 检查文件位置
ls -la .claude/commands/my-command.md

# 检查权限
chmod 644 .claude/commands/my-command.md

# 检查语法
head -n 20 .claude/commands/my-command.md

# 重启 Claude Code
claude --debug
```

**问题：参数未替换**

```bash
# 验证语法
grep '\$1' .claude/commands/my-command.md
grep '\$ARGUMENTS' .claude/commands/my-command.md

# 先用简单命令测试
echo "测试：\$1 和 \$2" > .claude/commands/test-args.md
```

**问题：Bash 命令未执行**

```bash
# 检查 allowed-tools
grep "allowed-tools" .claude/commands/my-command.md

# 验证命令语法
grep '!\`' .claude/commands/my-command.md

# 手动测试命令
date
echo "test"
```

**问题：文件引用不起作用**

```bash
# 检查 @ 语法
grep '@' .claude/commands/my-command.md

# 验证文件存在
ls -la /path/to/referenced/file

# 检查权限
chmod 644 /path/to/referenced/file
```

## 最佳实践

1. **尽早测试，频繁测试**：在开发过程中进行验证
2. **自动化验证**：使用脚本进行可重复的检查
3. **测试边缘场景**：不要只测试正常路径
4. **获取反馈**：在广泛发布前让他人测试
5. **记录测试**：保留测试场景以供回归测试
6. **生产环境监控**：发布后关注问题
7. **持续迭代**：根据真实使用数据进行改进
