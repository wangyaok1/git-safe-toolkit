# 🔐 Git Safe Toolkit

> 企业级 Git 安全保护工具，防止误操作导致代码丢失

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## ✨ 功能特性

- 🚫 **拦截危险命令**：自动拦截 7 种危险 Git 命令
- 🛡️ **自动备份**：执行危险操作前自动创建备份分支
- 🚀 **自动推送**：每次 commit 后自动推送到远程仓库
- ⚠️ **确认机制**：需要输入确认词才能执行危险操作
- 📋 **未推送提醒**：显示未推送的提交，防止数据丢失

## 🚫 拦截的危险命令

| 命令 | 风险描述 | 确认词 |
|------|---------|-------|
| `git reset --hard` | 丢失未提交的更改 | `I UNDERSTAND` |
| `git push --force` | 覆盖远程历史记录 | `FORCE` |
| `git clean -f` | 永久删除未跟踪文件 | `DELETE` |
| `git checkout -- .` | 丢弃未暂存的更改 | `DISCARD` |
| `git branch -D` | 强制删除分支 | `DELETE` |
| `git stash drop` | 删除暂存的更改 | `DROP` |
| `git commit --no-verify` | 跳过钩子（警告） | `SKIP` |

## 📦 一键安装

### 方法 1：curl 安装（推荐）

```bash
curl -fsSL https://raw.githubusercontent.com/wangyaok1/git-safe-toolkit/main/install.sh | bash
source ~/.zshrc
```

### 方法 2：克隆安装

```bash
git clone https://github.com/wangyaok1/git-safe-toolkit.git
cd git-safe-toolkit
./install.sh
source ~/.zshrc
```

## 🚀 使用方法

### 1. 全局保护（安装后自动生效）

安装完成后，所有终端中的 `git` 命令都会经过安全检查：

```bash
# 正常使用 git，无需任何改变
git add .
git commit -m "feat: add new feature"

# 危险命令会被拦截
git reset --hard HEAD~1
# 输出：🚫 危险操作被拦截: git reset --hard
# 需要输入 "I UNDERSTAND" 才能继续
```

### 2. 项目级自动推送（可选）

在项目目录下执行，启用自动推送：

```bash
cd your-project
git-safe-init
```

之后每次 `git commit` 都会自动推送到远程仓库。

## 🔧 配置

### 自定义确认词

编辑 `~/.git-safe-toolkit/git-safe.sh`，修改 `read -p` 中的确认词。

### 禁用特定检查

在 `git-safe.sh` 中注释掉不需要的检查逻辑。

## 📁 文件结构

```
~/.git-safe-toolkit/
├── git-safe.sh      # 核心拦截脚本
└── git-safe-init    # 项目初始化脚本
```

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 License

MIT License © 2025

