#!/bin/bash
# import-vibe-config.sh — Importe la config portable du depot vibe-config dans ~/.vibe (Linux/macOS).
# Pendant de scripts/import-vibe-config.ps1 (Windows) : memes fichiers, placeholders remplaces par $HOME.
# Usage : ./scripts/import-vibe-config.sh [CloneDir] [VibeHome]
set -euo pipefail

CLONE_DIR="${1:-$HOME/vibe-config}"
VIBE_HOME="${2:-$HOME/.vibe}"
HOME_PATH="$HOME"

untpl() {
  sed -e "s|__USERPROFILE_ESC__|$HOME_PATH|g" \
      -e "s|__USERPROFILE__|$HOME_PATH|g" \
      -e "s|__USERPROFILE_FWD__|$HOME_PATH|g"
}

copy_templated() {
  src="$1"; dest="$2"
  [ -f "$src" ] || return 0
  mkdir -p "$(dirname "$dest")"
  if [ -f "$dest" ] && [ ! -f "$dest.pre-import.bak" ]; then
    cp "$dest" "$dest.pre-import.bak"
  fi
  untpl < "$src" > "$dest"
}

# Fichiers top-level (variante Linux de config.toml et hooks.toml)
copy_templated "$CLONE_DIR/AGENTS.md"              "$VIBE_HOME/AGENTS.md"
copy_templated "$CLONE_DIR/config-linux.toml"      "$VIBE_HOME/config.toml"
copy_templated "$CLONE_DIR/hooks-linux.toml"       "$VIBE_HOME/hooks.toml"
copy_templated "$CLONE_DIR/ui_startup_config.json" "$VIBE_HOME/ui_startup_config.json"
copy_templated "$CLONE_DIR/trusted_folders.toml"   "$VIBE_HOME/trusted_folders.toml"

# hooks/ (fichiers top-level, templates)
for f in "$CLONE_DIR"/hooks/*; do
  [ -f "$f" ] || continue
  copy_templated "$f" "$VIBE_HOME/hooks/$(basename "$f")"
done

# Rendre les scripts hooks executables (le depot GitHub ne conserve pas le bit exec via l'API)
chmod +x "$VIBE_HOME"/hooks/*.sh 2>/dev/null || true

# skills/ et skills-registry-cache/store/ en binaire (pas de templating)
for d in skills skills-registry-cache/store; do
  src="$CLONE_DIR/$d"; dst="$VIBE_HOME/$d"
  [ -d "$src" ] || continue
  mkdir -p "$dst"
  cp -a "$src"/. "$dst"/
done

echo "Import termine dans $VIBE_HOME (backups: *.pre-import.bak). Lance Vibe ou /reload."
