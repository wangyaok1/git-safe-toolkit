#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  🔐 Git Safe Toolkit - 一键安装脚本                                           ║
# ║  GitHub: https://github.com/wangyaok1/git-safe-toolkit                        ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

set -e

echo ""
echo "╔══════════════════════════════════════════════════════════════════════════════╗"
echo "║  🔐 Git Safe Toolkit 安装程序                                                ║"
echo "╚══════════════════════════════════════════════════════════════════════════════╝"
echo ""

# 检测安装目录
INSTALL_DIR="$HOME/.git-safe-toolkit"
SHELL_RC="$HOME/.zshrc"

# 检测 shell 类型
if [[ "$SHELL" == *"bash"* ]]; then
  SHELL_RC="$HOME/.bashrc"
fi

# 1. 创建安装目录
echo "📁 创建安装目录: $INSTALL_DIR"
mkdir -p "$INSTALL_DIR"

# 2. 下载或复制 git-safe.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/git-safe.sh" ]]; then
  echo "📥 复制 git-safe.sh..."
  cp "$SCRIPT_DIR/git-safe.sh" "$INSTALL_DIR/"
else
  echo "📥 下载 git-safe.sh..."
  curl -fsSL https://raw.githubusercontent.com/wangyaok1/git-safe-toolkit/main/git-safe.sh -o "$INSTALL_DIR/git-safe.sh"
fi

chmod +x "$INSTALL_DIR/git-safe.sh"

# 3. 配置 alias
echo "⚙️  配置 git alias..."

# 检查是否已配置
if grep -q "git-safe-toolkit" "$SHELL_RC" 2>/dev/null; then
  echo "   ℹ️  alias 已存在，跳过配置"
else
  cat >> "$SHELL_RC" << EOF

# 🔐 Git Safe Toolkit - 拦截危险 Git 命令
alias git='source $INSTALL_DIR/git-safe.sh'
EOF
  echo "   ✅ alias 已添加到 $SHELL_RC"
fi

# 4. 提示安装 post-commit hook
echo ""
echo "╔══════════════════════════════════════════════════════════════════════════════╗"
echo "║  ✅ 安装完成！                                                               ║"
echo "╠══════════════════════════════════════════════════════════════════════════════╣"
echo "║                                                                              ║"
echo "║  请执行以下命令使配置生效：                                                   ║"
echo "║  source $SHELL_RC"
echo "║                                                                              ║"
echo "║  可选：为项目添加自动推送功能（需要在项目目录下执行）：                         ║"
echo "║  git-safe-init                                                               ║"
echo "║                                                                              ║"
echo "╚══════════════════════════════════════════════════════════════════════════════╝"
echo ""

# 5. 创建项目初始化脚本
cat > "$INSTALL_DIR/git-safe-init" << 'INITEOF'
#!/bin/bash
# 为当前项目添加自动推送 hook

if [[ ! -d ".git" ]]; then
  echo "❌ 错误：当前目录不是 Git 仓库"
  exit 1
fi

echo "🔧 为当前项目配置自动推送..."

# 创建 .husky 目录（如果不存在）
mkdir -p .husky

# 创建 post-commit hook
cat > .husky/post-commit << 'HOOKEOF'
#!/bin/sh

# 🔐 Git Safe Toolkit - 自动推送
BRANCH=$(git branch --show-current)

echo ""
echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║  🚀 自动推送中...                                                 ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

if git push origin ${BRANCH} 2>/dev/null; then
  echo "✅ 自动推送成功！代码已安全同步到远程仓库。"
else
  echo ""
  echo "╔══════════════════════════════════════════════════════════════════╗"
  echo "║  ⚠️  自动推送失败（可能是网络问题）                                ║"
  echo "║  请手动执行: git push origin ${BRANCH}                           ║"
  echo "╚══════════════════════════════════════════════════════════════════╝"
  echo ""
fi
HOOKEOF

chmod +x .husky/post-commit

# 配置 Git 使用 .husky 目录
git config core.hooksPath .husky

echo "✅ 自动推送已配置！每次 commit 后将自动推送到远程仓库。"
INITEOF

chmod +x "$INSTALL_DIR/git-safe-init"

# 添加 git-safe-init 到 PATH
if ! grep -q "git-safe-toolkit" "$SHELL_RC" 2>/dev/null || ! grep -q "PATH" "$SHELL_RC" 2>/dev/null; then
  echo "export PATH=\"\$PATH:$INSTALL_DIR\"" >> "$SHELL_RC"
fi

echo "✅ 安装完成！"

