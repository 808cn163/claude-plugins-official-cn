# 钩子推荐模式

钩子会自动响应 Claude Code 事件执行命令。它们非常适合需要一致执行的强制性操作和自动化任务。

**注意**：以下为常见模式。如需为此处未列出的工具/框架查找钩子，请使用网络搜索，以便为用户推荐最合适的钩子。

## 自动格式化钩子

### Prettier（JavaScript/TypeScript）
| 检测方式 | 文件存在 |
|----------|----------|
| `.prettierrc`、`.prettierrc.json`、`prettier.config.js` | ✓ |

**推荐**：在 Edit/Write 上添加 PostToolUse 钩子，自动格式化
**价值**：代码自动保持格式，无需手动操作

### ESLint（JavaScript/TypeScript）
| 检测方式 | 文件存在 |
|----------|----------|
| `.eslintrc`、`.eslintrc.json`、`eslint.config.js` | ✓ |

**推荐**：在 Edit/Write 上添加 PostToolUse 钩子，自动修复
**价值**：自动修复 lint 错误

### Black/isort（Python）
| 检测方式 | 文件存在 |
|----------|----------|
| `pyproject.toml` 含 black/isort、`.black`、`setup.cfg` | ✓ |

**推荐**：添加 PostToolUse 钩子格式化 Python 文件
**价值**：保持一致的 Python 代码格式

### Ruff（Python - 现代方案）
| 检测方式 | 文件存在 |
|----------|----------|
| `ruff.toml`、`pyproject.toml` 含 `[tool.ruff]` | ✓ |

**推荐**：添加 PostToolUse 钩子执行 lint + 格式化
**价值**：快速、全面的 Python 代码检查

### gofmt（Go）
| 检测方式 | 文件存在 |
|----------|----------|
| `go.mod` | ✓ |

**推荐**：添加 PostToolUse 钩子运行 gofmt
**价值**：标准的 Go 代码格式

### rustfmt（Rust）
| 检测方式 | 文件存在 |
|----------|----------|
| `Cargo.toml` | ✓ |

**推荐**：添加 PostToolUse 钩子运行 rustfmt
**价值**：标准的 Rust 代码格式

---

## 类型检查钩子

### TypeScript
| 检测方式 | 文件存在 |
|----------|----------|
| `tsconfig.json` | ✓ |

**推荐**：添加 PostToolUse 钩子运行 tsc --noEmit
**价值**：立即发现类型错误

### mypy/pyright（Python）
| 检测方式 | 文件存在 |
|----------|----------|
| `mypy.ini`、`pyrightconfig.json`、含 mypy 的 pyproject.toml | ✓ |

**推荐**：添加 PostToolUse 钩子执行类型检查
**价值**：捕获 Python 中的类型错误

---

## 保护钩子

### 屏蔽敏感文件编辑
| 检测方式 | 存在以下内容 |
|----------|--------------|
| `.env`、`.env.local`、`.env.production` | 环境变量文件 |
| `credentials.json`、`secrets.yaml` | 密钥文件 |
| `.git/` 目录 | Git 内部文件 |

**推荐**：添加 PreToolUse 钩子，屏蔽对这些路径的 Edit/Write 操作
**价值**：防止意外泄露密钥或破坏 git 结构

### 屏蔽锁文件编辑
| 检测方式 | 存在以下内容 |
|----------|--------------|
| `package-lock.json`、`yarn.lock`、`pnpm-lock.yaml` | JS 锁文件 |
| `Cargo.lock`、`poetry.lock`、`Pipfile.lock` | 其他锁文件 |

**推荐**：添加 PreToolUse 钩子屏蔽直接编辑
**价值**：锁文件应只通过包管理器更改

---

## 测试运行钩子

### Jest（JavaScript/TypeScript）
| 检测方式 | 存在以下内容 |
|----------|--------------|
| `jest.config.js`、package.json 中的 `jest` | 已配置 Jest |
| `__tests__/`、`*.test.ts`、`*.spec.ts` | 测试文件存在 |

**推荐**：添加 PostToolUse 钩子，编辑后运行相关测试
**价值**：对更改立即获得测试反馈

### pytest（Python）
| 检测方式 | 存在以下内容 |
|----------|--------------|
| `pytest.ini`、含 pytest 的 `pyproject.toml` | 已配置 pytest |
| `tests/`、`test_*.py` | 测试文件存在 |

**推荐**：添加 PostToolUse 钩子，对变更文件运行 pytest
**价值**：立即获得测试反馈

---

## 快速参考：检测信号 → 推荐钩子

| 检测到 | 推荐此钩子 |
|--------|------------|
| Prettier 配置 | 编辑/写入时自动格式化 |
| ESLint 配置 | 编辑/写入时自动检查 |
| Ruff/Black 配置 | 自动格式化 Python |
| tsconfig.json | 编辑时类型检查 |
| 测试目录 | 编辑时运行相关测试 |
| .env 文件 | 屏蔽 .env 编辑 |
| 锁文件 | 屏蔽锁文件编辑 |
| Go 项目 | 编辑时运行 gofmt |
| Rust 项目 | 编辑时运行 rustfmt |

---

## 通知钩子

通知钩子在 Claude Code 发送通知时触发。使用匹配器按通知类型过滤。

### 权限提醒
| 匹配器 | 使用场景 |
|--------|----------|
| `permission_prompt` | 当 Claude 请求权限时发出提醒 |

**推荐**：播放提示音、发送桌面通知或记录权限请求日志
**价值**：多任务处理时不错过任何权限提示

### 空闲通知
| 匹配器 | 使用场景 |
|--------|----------|
| `idle_prompt` | 当 Claude 等待输入超过 60 秒时发出提醒 |

**推荐**：当 Claude 需要关注时播放提示音或发送通知
**价值**：及时知道 Claude 何时准备好等待你的输入

### 示例配置

```json
{
  "hooks": {
    "Notification": [
      {
        "matcher": "permission_prompt",
        "hooks": [
          {
            "type": "command",
            "command": "afplay /System/Library/Sounds/Ping.aiff"
          }
        ]
      },
      {
        "matcher": "idle_prompt",
        "hooks": [
          {
            "type": "command",
            "command": "osascript -e 'display notification \"Claude 正在等待\" with title \"Claude Code\"'"
          }
        ]
      }
    ]
  }
}
```

### 可用匹配器

| 匹配器 | 触发时机 |
|--------|----------|
| `permission_prompt` | Claude 需要工具使用权限时 |
| `idle_prompt` | Claude 等待输入超过 60 秒时 |
| `auth_success` | 认证成功时 |
| `elicitation_dialog` | MCP 工具需要输入时 |

---

## 快速参考：检测信号 → 推荐钩子

| 检测到 | 推荐此钩子 |
|--------|------------|
| Prettier 配置 | 编辑/写入时自动格式化 |
| ESLint 配置 | 编辑/写入时自动检查 |
| Ruff/Black 配置 | 自动格式化 Python |
| tsconfig.json | 编辑时类型检查 |
| 测试目录 | 编辑时运行相关测试 |
| .env 文件 | 屏蔽 .env 编辑 |
| 锁文件 | 屏蔽锁文件编辑 |
| Go 项目 | 编辑时运行 gofmt |
| Rust 项目 | 编辑时运行 rustfmt |
| 多任务工作流 | 通知钩子发出提醒 |

---

## 钩子放置位置

钩子配置在 `.claude/settings.json` 中：

```
.claude/
└── settings.json  ← 钩子配置写在这里
```

如果 `.claude/` 目录不存在，建议先创建该目录。
