# JDTLS LSP 插件

该插件为 Claude Code 提供 Java 语言服务器协议（LSP）支持，使用 Eclipse JDT 语言服务器（JDTLS）。

## 功能

- Java 代码补全
- 跳转到定义
- 查找引用
- 悬停文档
- 诊断信息（错误、警告）
- 代码操作与重构
- 符号搜索

## 前提条件

- Java 17 或更高版本
- JDTLS（Eclipse JDT 语言服务器）

## 安装

### 安装 JDTLS

**macOS（使用 Homebrew）：**
```bash
brew install jdtls
```

**手动安装：**
从 [Eclipse JDT 语言服务器发布页面](https://github.com/eclipse-jdtls/eclipse.jdt.ls/releases) 下载最新版本。

## 配置

该插件通过 `.claude-plugin/plugin.json` 文件自动配置 LSP 集成。

## 使用方法

安装插件后，在 Java 项目中使用 Claude Code 时，将自动启用 Java 语言服务器功能。

## 故障排查

如果 LSP 功能无法正常工作：

1. 确认 `jdtls` 命令可在 PATH 中访问
2. 检查 Java 版本是否兼容（需要 Java 17+）
3. 验证工作区目录是否为有效的 Java 项目
