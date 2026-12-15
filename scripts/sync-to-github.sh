#!/bin/bash
# sync-to-github.sh — Pousse la partie portable de ~/.vibe vers le depot vibe-config (Linux/macOS).
# Pendant de scripts/sync-to-github.ps1 (Windows) : templating des chemins puis commit + push.
# Fichiers geres pilotes par manifest.toml (source unique de verite, aucun fallback embarque).
# Usage : ./scripts/sync-to-github.sh [CloneDir] [VibeHome] [Message]
set -euo pipefail

CLONE_DIR="${1:-$HOME/vibe-config}"
VIBE_HOME="${2:-$HOME/.vibe}"
MESSAGE="${3:-sync config $(date '+%Y-%m-%d %H:%M')}"
HOME_PATH="$HOME"

# Preconditions : clone git + manifeste + VibeHome + git disponible
[ -d "$CLONE_DIR" ] || { echo "ERREUR : depot introuvable : $CLONE_DIR" >&2; exit 1; }
[ -d "$CLONE_DIR/.git" ] || { echo "ERREUR : pas un clone git : $CLONE_DIR (git clone d abord)" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "ERREUR : git introuvable dans le PATH." >&2; exit 1; }
[ -d "$VIBE_HOME" ] || { echo "ERREUR : $VIBE_HOME absent — rien a synchroniser." >&2; exit 1; }

# --- manifest.toml : source unique de verite (parseur awk, bash 3.2, sans dependance) ---
# Tolere CRLF et BOM en lecture ; refuse tout ecart de format par un message explicite.
# Aucun fallback embarque : un manifeste absent ou invalide est une erreur fatale.
MF_PATH=""
MF_TAB="$(printf '\t')"

mf_flat() {
  LC_ALL=C tr -d '\r' < "$MF_PATH" | LC_ALL=C awk -v BOM="$(printf '\357\273\277')" '
    function trim(s) { gsub(/^[ \t]+/, "", s); gsub(/[ \t]+$/, "", s); return s }
    NR == 1 && substr($0, 1, 3) == BOM { $0 = substr($0, 4) }
    {
      t = trim($0)
      if (t == "") next
      if (substr(t, 1, 1) == "#") next
      if (substr(t, 1, 2) == "[[" && substr(t, length(t) - 1, 2) == "]]") {
        sect = trim(substr(t, 3, length(t) - 4))
        if (sect != "file" && sect != "hook" && sect != "dir") { printf "ERR\t0\tsection inconnue\t%s\n", sect; sect = "?"; next }
        idx[sect]++
        next
      }
      eq = index(t, "=")
      if (eq < 2) { printf "ERR\t0\tligne sans cle\t%s\n", t; next }
      k = trim(substr(t, 1, eq - 1))
      v = trim(substr(t, eq + 1))
      if (k !~ /^[a-z_]+$/) { printf "ERR\t0\tcle invalide\t%s\n", k; next }
      if (substr(v, 1, 1) == "\"") {
        if (substr(v, length(v), 1) != "\"") { printf "ERR\t0\tvaleur non supportee\t%s\n", k; next }
        v = substr(v, 2, length(v) - 2)
        if (index(v, "\"") > 0) { printf "ERR\t0\tvaleur non supportee\t%s\n", k; next }
      } else if (v !~ /^[0-9]+$/) { printf "ERR\t0\tvaleur non supportee\t%s\n", k; next }
      if (sect == "") {
        if (k == "version") { printf "meta\t1\t%s\t%s\n", k, v } else { printf "ERR\t0\tcle hors section\t%s\n", k }
        next
      }
      if (sect == "?") next
      printf "%s\t%d\t%s\t%s\n", sect, idx[sect], k, v
    }
  '
}

mf_get() {
  mf_flat | awk -F "$MF_TAB" -v s="$1" -v i="$2" -v k="$3" \
    '$1 == s && $2 + 0 == i + 0 && $3 == k && !f { v = $4; f = 1 } END { if (f) print v }'
}
mf_rows() {
  mf_flat | awk -F "$MF_TAB" -v s="$1" '$1 == s && $2 + 0 > m { m = $2 + 0 } END { print m + 0 }'
}
mf_errors() {
  mf_flat | awk -F "$MF_TAB" '$1 == "ERR" { printf "  %s : %s\n", $3, $4 }'
}
mf_open() {
  MF_PATH="$1"
  if [ ! -f "$MF_PATH" ]; then
    echo "ERREUR : manifest.toml introuvable : $MF_PATH" >&2
    echo "         Clone incomplet ou trop ancien : git pull (ou re-cloner) le depot vibe-config." >&2
    exit 1
  fi
  errs="$(mf_errors)"
  if [ -n "$errs" ]; then
    echo "ERREUR : $MF_PATH invalide :" >&2
    echo "$errs" >&2
    exit 1
  fi
  if [ "$(mf_get meta 1 version)" != "1" ]; then
    echo "ERREUR : $MF_PATH : version non supportee (attendu : 1)." >&2
    exit 1
  fi
  if [ "$(mf_rows file)" -eq 0 ]; then
    echo "ERREUR : $MF_PATH : aucune section [[file]]." >&2
    exit 1
  fi
}

mf_open "$CLONE_DIR/manifest.toml"

tpl() {
  sed -e "s|$HOME_PATH|__USERPROFILE_FWD__|g"
}

copy_to_clone() {
  src="$1"; rel="$2"
  if [ ! -f "$src" ]; then echo "ATTENTION : fichier local absent, ignore : $src"; return 0; fi
  mkdir -p "$CLONE_DIR/$(dirname "$rel")"
  tpl < "$src" > "$CLONE_DIR/$rel"
}

# Sur Linux : la config locale alimente les variantes -linux du depot, pilote par manifest.toml
i=1; n="$(mf_rows file)"
while [ "$i" -le "$n" ]; do
  dest="$(mf_get file "$i" dest)"
  rel="$(mf_get file "$i" linux)"
  tplf="$(mf_get file "$i" tpl)"
  if [ "$tplf" = "0" ]; then
    if [ -f "$VIBE_HOME/$dest" ]; then mkdir -p "$CLONE_DIR/$(dirname "$rel")"; cp "$VIBE_HOME/$dest" "$CLONE_DIR/$rel"; else echo "ATTENTION : fichier local absent, ignore : $VIBE_HOME/$dest"; fi
  else
    copy_to_clone "$VIBE_HOME/$dest" "$rel"
  fi
  i=$((i + 1))
done

for f in "$VIBE_HOME"/hooks/*; do
  [ -f "$f" ] || continue
  copy_to_clone "$f" "hooks/$(basename "$f")"
done

# Repertoires en binaire (pas de templating), pilotes par manifest.toml
i=1; n="$(mf_rows dir)"
while [ "$i" -le "$n" ]; do
  rel="$(mf_get dir "$i" path)"
  src="$VIBE_HOME/$rel"; dst="$CLONE_DIR/$rel"
  if [ ! -d "$src" ]; then echo "ATTENTION : repertoire local absent, ignore : $src"; i=$((i + 1)); continue; fi
  if [ -z "$(ls -A "$src" 2>/dev/null)" ]; then echo "ATTENTION : repertoire vide, ignore : $src"; i=$((i + 1)); continue; fi
  mkdir -p "$dst"
  cp -a "$src"/. "$dst"/
  i=$((i + 1))
done

cd "$CLONE_DIR" || exit 1
git add -A
if ! git commit -m "$MESSAGE"; then
  if [ -z "$(git status --porcelain)" ]; then
    echo "Rien a committer."
  else
    echo "ERREUR : git commit a echoue — voir messages git ci-dessus." >&2
    exit 1
  fi
fi
git push
echo "Config synchronisee vers TheskellMalo/vibe-config."
