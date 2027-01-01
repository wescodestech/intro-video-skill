#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/skills/intro-video"

install_skill() {
  local dest="$1"
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  cp -R "$SRC" "$dest"
  echo "installed $dest"
}

install_skill "$HOME/.cursor/skills/intro-video"
install_skill "$HOME/.claude/skills/intro-video"

STORE="$HOME/Library/Application Support/Cursor/AgentStores"
if [[ -d "$STORE" ]]; then
  for dir in "$STORE"/cursor_agent_stores/*/files; do
    if [[ -d "$dir" ]]; then
      install_skill "$dir/skills/intro-video"
    fi
  done
fi
