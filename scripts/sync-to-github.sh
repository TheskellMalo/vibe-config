#!/bin/bash
# sync-to-github.sh — Pousse la partie portable de ~/.vibe vers le depot vibe-config (Linux/macOS).
# Pendant de scripts/sync-to-github.ps1 (Windows) : templating des chemins puis commit + push.
# Usage : ./scripts/sync-to-github.sh [CloneDir] [VibeHome] [Message]
set -euo pipefail

CLONE_DIR="${1:-$HOME/vibe-config}"
VIBE_HOME="${2:-$HOME/.vibe}"
MESSAGE="${3:-sync config $(date '+%Y-%m-%d %H:%M')}"
HOME_PATH="$HOME"

tpl() {
  sed -e "s|$HOME_PATH|__USERPROFILE_FWD__|g"
}

copy_to_clone() {
  src="$1"; rel="$2"
  [ -f "$src" ] || return 0
  mkdir -p "$CLONE_DIR/$(dirname "$rel")"
  tpl < "$src" > "$CLONE_DIR/$rel"
}

# Sur Linux : la config locale alimente les variantes -linux du depot
copy_to_clone "$VIBE_HOME/AGENTS.md"              "AGENTS.md"
copy_to_clone "$VIBE_HOME/config.toml"            "config-linux.toml"
copy_to_clone "$VIBE_HOME/hooks.toml"             "hooks-linux.toml"
copy_to_clone "$VIBE_HOME/ui_startup_config.json" "ui_startup_config.json"
copy_to_clone "$VIBE_HOME/trusted_folders.toml"   "trusted_folders.toml"

for f in "$VIBE_HOME"/hooks/*; do
  [ -f "$f" ] || continue
  copy_to_clone "$f" "hooks/$(basename "$f")"
done

# skills/ et skills-registry-cache/store/ en binaire (pas de templating)
for d in skills skills-registry-cache/store; do
  src="$VIBE_HOME/$d"; dst="$CLONE_DIR/$d"
  [ -d "$src" ] || continue
  mkdir -p "$dst"
  cp -a "$src"/. "$dst"/
done

cd "$CLONE_DIR"
git add -A
git commit -m "$MESSAGE" || echo "Rien a committer."
git push
echo "Config synchronisee vers TheskellMalo/vibe-config."
