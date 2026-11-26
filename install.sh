#!/usr/bin/env bash
set -euo pipefail

# 幂等装配脚本：将 ~/.agents 下的全局规则与共享 Skills 软链到本机各 AI 工具目录
# 兼容 macOS 与 Linux（按当前 $HOME 动态生成软链），不会修改各工具本地私有 Skills（如 claude-sg-sessions）

AGENTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
REPLACE_COPIES=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --replace-copies) REPLACE_COPIES=1 ;;
    -h|--help)
      cat <<'EOF'
用法: ./install.sh [选项]

选项:
  --dry-run         仅打印计划执行的操作，不修改文件
  --replace-copies  将各工具 skills/ 中与本仓库同名的历史硬拷贝目录替换为软链
  -h, --help        显示帮助
EOF
      exit 0
      ;;
    *)
      echo "未知参数: $arg" >&2
      exit 1
      ;;
  esac
done

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

link_rule() {
  local src="$1"
  local dst="$2"
  local parent
  parent="$(dirname "$dst")"

  if [ ! -d "$parent" ]; then
    run mkdir -p "$parent"
  fi

  if [ -L "$dst" ]; then
    local cur
    cur="$(readlink "$dst")"
    if [ "$cur" = "$src" ]; then
      echo "[ok]   规则已链接: $dst -> $src"
      return
    fi
  elif [ -e "$dst" ]; then
    local backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
    echo "[bak]  备份已有规则文件: $dst -> $backup"
    run mv "$dst" "$backup"
  fi

  echo "[link] $dst -> $src"
  run ln -sfn "$src" "$dst"
}

sync_skills_dir() {
  local tool_skills_dir="$1"
  local src_skills_dir="$AGENTS_DIR/skills"

  if [ ! -d "$tool_skills_dir" ]; then
    run mkdir -p "$tool_skills_dir"
  fi

  # 1. 清理指向 .agents/skills 但已不存在的断链
  local entry target
  for entry in "$tool_skills_dir"/*; do
    [ -L "$entry" ] || continue
    target="$(readlink "$entry")"
    case "$target" in
      *"/.agents/skills/"*|"$AGENTS_DIR/skills/"*|*"/.claude/skills/"*)
        if [ ! -e "$entry" ]; then
          echo "[clean] 移除失效技能链接: $entry"
          run rm "$entry"
        fi
        ;;
    esac
  done

  # 2. 软链本仓库中的所有共享技能
  [ -d "$src_skills_dir" ] || return 0
  local skill_dir skill_name dst
  for skill_dir in "$src_skills_dir"/*; do
    [ -d "$skill_dir" ] || continue
    skill_name="$(basename "$skill_dir")"
    dst="$tool_skills_dir/$skill_name"

    if [ -L "$dst" ]; then
      local cur
      cur="$(readlink "$dst")"
      if [ "$cur" = "$skill_dir" ]; then
        continue
      fi
      echo "[link] 更新技能链接: $dst -> $skill_dir"
      run ln -sfn "$skill_dir" "$dst"
    elif [ -d "$dst" ]; then
      if [ "$REPLACE_COPIES" -eq 1 ]; then
        echo "[sync] 替换同名副本为软链: $dst -> $skill_dir"
        run rm -rf "$dst"
        run ln -sfn "$skill_dir" "$dst"
      else
        echo "[skip] 目标为本地目录（加 --replace-copies 可替换为软链）: $dst"
      fi
    else
      echo "[link] 新增技能链接: $dst -> $skill_dir"
      run ln -sfn "$skill_dir" "$dst"
    fi
  done
}

echo "=== 1. 装配全局规则 (AGENTS.md) ==="
link_rule "$AGENTS_DIR/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link_rule "$AGENTS_DIR/AGENTS.md" "$HOME/.codex/AGENTS.md"
link_rule "$AGENTS_DIR/AGENTS.md" "$HOME/.gemini/GEMINI.md"

echo ""
echo "=== 2. 同步共享 Skills ==="
# 核心三大工具（目录已存在即同步）
for tool_root in "$HOME/.claude" "$HOME/.codex"; do
  [ -d "$tool_root" ] && sync_skills_dir "$tool_root/skills"
done

# Gemini CLI 与 Antigravity
[ -d "$HOME/.gemini/config" ] && sync_skills_dir "$HOME/.gemini/config/skills"
[ -d "$HOME/.gemini/skills" ] && sync_skills_dir "$HOME/.gemini/skills"

# 其他本机已安装工具（仅当对应目录存在时同步，不主动建空目录）
for extra_dir in \
  "$HOME/.cursor/skills" \
  "$HOME/.kiro/skills" \
  "$HOME/.trae/skills" \
  "$HOME/.copilot/skills"; do
  [ -d "$extra_dir" ] && sync_skills_dir "$extra_dir"
done

echo ""
echo "装配完成。"
