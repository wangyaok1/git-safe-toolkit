#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  🔐 Git Safe Toolkit v2.0 - 企业级 Git 安全保护                               ║
# ║  GitHub: https://github.com/wangyaok1/git-safe-toolkit                        ║
# ║                                                                              ║
# ║  功能：                                                                       ║
# ║  - 拦截 7 种危险 Git 命令                                                     ║
# ║  - 自动创建备份分支                                                           ║
# ║  - 显示未推送的提交警告                                                       ║
# ║  - 需要输入确认词才能执行危险操作                                              ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

# 获取真实的 git 命令路径
GIT_BIN="/usr/bin/git"

# ═══════════════════════════════════════════════════════════════════════════════
# 危险命令检测函数
# ═══════════════════════════════════════════════════════════════════════════════

# 检测 git reset --hard
is_reset_hard() {
  for arg in "$@"; do
    if [[ "$arg" == "--hard" ]]; then
      return 0
    fi
  done
  return 1
}

# 检测 git push --force 或 -f
is_force_push() {
  if [[ "$1" == "push" ]]; then
    for arg in "$@"; do
      if [[ "$arg" == "--force" || "$arg" == "-f" || "$arg" == "--force-with-lease" ]]; then
        return 0
      fi
    done
  fi
  return 1
}

# 检测 git clean -f
is_clean_force() {
  if [[ "$1" == "clean" ]]; then
    for arg in "$@"; do
      if [[ "$arg" == "-f" || "$arg" == "-fd" || "$arg" == "-fx" || "$arg" == "-fdx" ]]; then
        return 0
      fi
    done
  fi
  return 1
}

# 检测 git checkout -- . 或 git checkout .
is_checkout_discard() {
  if [[ "$1" == "checkout" ]]; then
    if [[ "$2" == "--" && "$3" == "." ]] || [[ "$2" == "." ]]; then
      return 0
    fi
  fi
  return 1
}

# 检测 git branch -D
is_branch_force_delete() {
  if [[ "$1" == "branch" ]]; then
    for arg in "$@"; do
      if [[ "$arg" == "-D" ]]; then
        return 0
      fi
    done
  fi
  return 1
}

# 检测 git stash drop/clear
is_stash_drop() {
  if [[ "$1" == "stash" ]]; then
    if [[ "$2" == "drop" || "$2" == "clear" ]]; then
      return 0
    fi
  fi
  return 1
}

# 检测 commit --no-verify
is_no_verify_commit() {
  if [[ "$1" == "commit" ]]; then
    for arg in "$@"; do
      if [[ "$arg" == "--no-verify" || "$arg" == "-n" ]]; then
        return 0
      fi
    done
  fi
  return 1
}

# ═══════════════════════════════════════════════════════════════════════════════
# 警告显示函数
# ═══════════════════════════════════════════════════════════════════════════════

show_warning() {
  local cmd_name="$1"
  local risk_desc="$2"
  
  echo ""
  echo "╔══════════════════════════════════════════════════════════════════════════════╗"
  echo "║  🚫 危险操作被拦截: $cmd_name"
  echo "╠══════════════════════════════════════════════════════════════════════════════╣"
  echo "║  ⚠️  风险: $risk_desc"
  echo "╚══════════════════════════════════════════════════════════════════════════════╝"
  echo ""
}

# 自动创建备份
auto_backup() {
  local BRANCH=$($GIT_BIN branch --show-current 2>/dev/null)
  local BACKUP="backup-$(date +%Y%m%d-%H%M%S)"
  
  echo "🛡️ 自动创建备份分支: $BACKUP"
  $GIT_BIN branch "$BACKUP" 2>/dev/null
  
  # 显示未推送的提交
  local UNPUSHED=$($GIT_BIN log origin/${BRANCH}..HEAD --oneline 2>/dev/null)
  if [ -n "$UNPUSHED" ]; then
    echo ""
    echo "📋 以下提交尚未推送到远程："
    echo "$UNPUSHED"
    echo ""
  fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# 主逻辑
# ═══════════════════════════════════════════════════════════════════════════════

# 1. git reset --hard
if [[ "$1" == "reset" ]] && is_reset_hard "$@"; then
  show_warning "git reset --hard" "会丢失所有未提交的更改和未推送的提交"
  auto_backup
  read -p "输入 'I UNDERSTAND' 确认执行: " confirm
  if [[ "$confirm" == "I UNDERSTAND" ]]; then
    $GIT_BIN "$@"
  else
    echo "❌ 操作已取消"
    return 1 2>/dev/null || exit 1
  fi

# 2. git push --force
elif is_force_push "$@"; then
  show_warning "git push --force" "会覆盖远程仓库的历史记录，其他人的工作可能丢失"
  read -p "输入 'FORCE' 确认执行: " confirm
  if [[ "$confirm" == "FORCE" ]]; then
    $GIT_BIN "$@"
  else
    echo "❌ 操作已取消"
    return 1 2>/dev/null || exit 1
  fi

# 3. git clean -f
elif is_clean_force "$@"; then
  show_warning "git clean -f" "会永久删除所有未跟踪的文件"
  echo "📋 将被删除的文件："
  $GIT_BIN clean -n "${@:2}"
  echo ""
  read -p "输入 'DELETE' 确认执行: " confirm
  if [[ "$confirm" == "DELETE" ]]; then
    $GIT_BIN "$@"
  else
    echo "❌ 操作已取消"
    return 1 2>/dev/null || exit 1
  fi

# 4. git checkout -- .
elif is_checkout_discard "$@"; then
  show_warning "git checkout -- ." "会丢弃所有未暂存的更改"
  echo "📋 将被丢弃的更改："
  $GIT_BIN diff --stat
  echo ""
  read -p "输入 'DISCARD' 确认执行: " confirm
  if [[ "$confirm" == "DISCARD" ]]; then
    $GIT_BIN "$@"
  else
    echo "❌ 操作已取消"
    return 1 2>/dev/null || exit 1
  fi

# 5. git branch -D
elif is_branch_force_delete "$@"; then
  show_warning "git branch -D" "会强制删除分支，未合并的更改将丢失"
  read -p "输入 'DELETE' 确认执行: " confirm
  if [[ "$confirm" == "DELETE" ]]; then
    $GIT_BIN "$@"
  else
    echo "❌ 操作已取消"
    return 1 2>/dev/null || exit 1
  fi

# 6. git stash drop/clear
elif is_stash_drop "$@"; then
  show_warning "git stash drop/clear" "会永久删除暂存的更改"
  read -p "输入 'DROP' 确认执行: " confirm
  if [[ "$confirm" == "DROP" ]]; then
    $GIT_BIN "$@"
  else
    echo "❌ 操作已取消"
    return 1 2>/dev/null || exit 1
  fi

# 7. git commit --no-verify (拦截并警告)
elif is_no_verify_commit "$@"; then
  show_warning "git commit --no-verify" "会跳过 pre-commit 和 post-commit 钩子，自动推送将失效！"
  echo "💡 建议: 移除 --no-verify 参数以保持自动推送保护"
  echo ""
  read -p "输入 'SKIP' 确认跳过钩子: " confirm
  if [[ "$confirm" == "SKIP" ]]; then
    $GIT_BIN "$@"
    echo ""
    echo "⚠️  警告: 自动推送已跳过！请手动执行 git push"
  else
    echo "❌ 操作已取消"
    return 1 2>/dev/null || exit 1
  fi

# 正常命令：直接执行
else
  $GIT_BIN "$@"
fi

