#!/usr/bin/env bash
# 让 GitHub 工作副本与用户级已安装 skill 始终指向同一份文件。
# 用法：scripts/sync_skill.sh [install|status|push|pack|uninstall]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_DIR="$HOME/.workbuddy/skills"
SKILL_LINK="$SKILLS_DIR/ios-game-advisor"
BACKUP_PREFIX="$SKILLS_DIR/.ios-game-advisor.backup."

cmd_status() {
  echo "仓库目录: $REPO_DIR"
  echo "已安装路径: $SKILL_LINK"
  if [ -L "$SKILL_LINK" ]; then
    local target
    target="$(readlink "$SKILL_LINK")"
    echo "链接目标: $target"
    if [ "$target" = "$REPO_DIR" ]; then
      echo "状态: ✅ 已同步（同一份文件，改一处立即生效）"
    else
      echo "状态: ⚠️ 软链指向其他位置"
    fi
  elif [ -d "$SKILL_LINK" ]; then
    echo "状态: ⚠️ 独立目录副本，未同步"
  else
    echo "状态: ❌ 不存在"
  fi
  echo "--- git ---"
  git -C "$REPO_DIR" status -sb
}

cmd_install() {
  if [ -L "$SKILL_LINK" ]; then
    local target
    target="$(readlink "$SKILL_LINK")"
    if [ "$target" = "$REPO_DIR" ]; then
      echo "已同步，无需操作。"
      cmd_status
      return 0
    fi
    echo "错误：$SKILL_LINK 已是指向 $target 的软链，未自动覆盖。" >&2
    exit 1
  fi
  if [ -d "$SKILL_LINK" ]; then
    local backup="${BACKUP_PREFIX}$(date +%Y%m%d%H%M%S)"
    mv "$SKILL_LINK" "$backup"
    echo "已备份原目录：$backup"
  fi
  mkdir -p "$SKILLS_DIR"
  ln -s "$REPO_DIR" "$SKILL_LINK"
  echo "已建立软链：$SKILL_LINK -> $REPO_DIR"
  cmd_status
}

cmd_push() {
  if [ ! -L "$SKILL_LINK" ] || [ "$(readlink "$SKILL_LINK")" != "$REPO_DIR" ]; then
    echo "错误：请先运行 install 建立同步软链。" >&2
    exit 1
  fi
  git -C "$REPO_DIR" add -- SKILL.md references scripts
  if git -C "$REPO_DIR" diff --cached --quiet; then
    echo "无待提交变更。"
  else
    git -C "$REPO_DIR" commit -m "Sync ios-game-advisor skill updates"
  fi
  git -C "$REPO_DIR" push
}

cmd_uninstall() {
  if [ ! -L "$SKILL_LINK" ]; then
    echo "错误：$SKILL_LINK 不是软链，无需卸载。" >&2
    exit 1
  fi
  rm "$SKILL_LINK"
  local latest
  latest="$(ls -1d "${BACKUP_PREFIX}"* 2>/dev/null | tail -1 || true)"
  if [ -n "$latest" ]; then
    mv "$latest" "$SKILL_LINK"
    echo "已恢复备份：$latest -> $SKILL_LINK"
  else
    echo "已移除软链（无备份可恢复）。"
  fi
  cmd_status
}

cmd_pack() {
  python3 "$REPO_DIR/scripts/pack_skill.py"
}

case "${1:-install}" in
  install) cmd_install ;;
  status) cmd_status ;;
  push) cmd_push ;;
  pack) cmd_pack ;;
  uninstall) cmd_uninstall ;;
  *) echo "用法：$0 [install|status|push|pack|uninstall]" >&2; exit 1 ;;
esac
