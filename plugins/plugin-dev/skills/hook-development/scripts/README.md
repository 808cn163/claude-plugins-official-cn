# 钩子开发实用脚本

这些脚本用于在部署前验证、测试和检查钩子实现。

## validate-hook-schema.sh

验证 `hooks.json` 配置文件的结构是否正确，并检查常见问题。

**用法：**
```bash
./validate-hook-schema.sh path/to/hooks.json
```

**检查项：**
- JSON 语法是否有效
- 必填字段是否存在
- 钩子事件名称是否合法
- 钩子类型是否正确（command/prompt）
- 超时值是否在有效范围内
- 是否存在硬编码路径
- 提示词钩子与事件的兼容性

**示例：**
```bash
cd my-plugin
./validate-hook-schema.sh hooks/hooks.json
```

## test-hook.sh

在部署到 Claude Code 之前，使用示例输入测试单个钩子脚本。

**用法：**
```bash
./test-hook.sh [选项] <钩子脚本> <测试输入.json>
```

**选项：**
- `-v, --verbose` — 显示详细执行信息
- `-t, --timeout N` — 设置超时秒数（默认：60）
- `--create-sample <事件类型>` — 生成示例测试输入

**示例：**
```bash
# 创建示例测试输入
./test-hook.sh --create-sample PreToolUse > test-input.json

# 测试钩子脚本
./test-hook.sh my-hook.sh test-input.json

# 使用详细输出和自定义超时进行测试
./test-hook.sh -v -t 30 my-hook.sh test-input.json
```

**功能：**
- 设置正确的环境变量（CLAUDE_PROJECT_DIR、CLAUDE_PLUGIN_ROOT）
- 测量执行时间
- 验证输出 JSON
- 显示退出码及其含义
- 捕获环境文件输出

## hook-linter.sh

检查钩子脚本中的常见问题和最佳实践违规。

**用法：**
```bash
./hook-linter.sh <钩子脚本.sh> [钩子脚本2.sh ...]
```

**检查项：**
- 是否存在 shebang
- 是否使用 `set -euo pipefail`
- 是否从 stdin 读取输入
- 错误处理是否正确
- 变量是否加引号（防注入）
- 退出码是否使用正确
- 是否存在硬编码路径
- 是否存在长时间运行的代码
- 错误信息是否输出到 stderr
- 是否进行了输入验证

**示例：**
```bash
# 检查单个脚本
./hook-linter.sh ../examples/validate-write.sh

# 检查多个脚本
./hook-linter.sh ../examples/*.sh
```

## 典型工作流

1. **编写钩子脚本**
   ```bash
   vim my-plugin/scripts/my-hook.sh
   ```

2. **检查脚本**
   ```bash
   ./hook-linter.sh my-plugin/scripts/my-hook.sh
   ```

3. **创建测试输入**
   ```bash
   ./test-hook.sh --create-sample PreToolUse > test-input.json
   # 按需编辑 test-input.json
   ```

4. **测试钩子**
   ```bash
   ./test-hook.sh -v my-plugin/scripts/my-hook.sh test-input.json
   ```

5. **添加到 hooks.json**
   ```bash
   # 编辑 my-plugin/hooks/hooks.json
   ```

6. **验证配置**
   ```bash
   ./validate-hook-schema.sh my-plugin/hooks/hooks.json
   ```

7. **在 Claude Code 中测试**
   ```bash
   claude --debug
   ```

## 提示

- 在部署前务必测试钩子，避免影响用户工作流
- 使用详细模式（`-v`）调试钩子行为
- 检查 linter 输出，排查安全和最佳实践问题
- 每次修改 hooks.json 后都要进行验证
- 为各种场景创建不同的测试输入（安全操作、危险操作、边缘情况）

## 常见问题

### 钩子不执行

检查：
- 脚本是否有 shebang（`#!/bin/bash`）
- 脚本是否可执行（`chmod +x`）
- hooks.json 中的路径是否正确（使用 `${CLAUDE_PLUGIN_ROOT}`）

### 钩子超时

- 减少 hooks.json 中的超时时间
- 优化钩子脚本性能
- 移除长时间运行的操作

### 钩子静默失败

-