#!/bin/bash
# import-vibe-config.sh — Importe la config portable du depot vibe-config dans ~/.vibe (Linux/macOS).
# Pendant de scripts/import-vibe-config.ps1 (Windows) : memes fichiers, placeholders remplaces par $HOME.
# Fichiers geres pilotes par manifest.toml (source unique de verite, aucun fallback embarque).
# Usage : ./scripts/import-vibe-config.sh [--profile all|desktop|cli] [CloneDir] [VibeHome]
#   --profile : surface cible (defaut : $VIBE_PROFILE, sinon ~/.vibe/.vibe-profile, sinon "desktop").
#   "web" est refuse : profil serveur (synchro compte), jamais importe en local.
#   Le choix retenu est persiste dans $VIBE_HOME/.vibe-profile.
set -euo pipefail

PROFILE=""
POSITIONAL=()
prev=""
for a in "$@"; do
  if [ "$prev" = "--profile" ]; then PROFILE="$a"; prev=""; continue; fi
  case "$a" in
    --profile=*) PROFILE="${a#--profile=}" ;;
    --profile) prev="$a" ;;
    *) POSITIONAL+=("$a") ;;
  esac
  prev="$a"
done
VIBE_HOME="${POSITIONAL[1]:-$HOME/.vibe}"
if [ -z "$PROFILE" ] && [ -n "${VIBE_PROFILE:-}" ]; then PROFILE="$VIBE_PROFILE"; fi
if [ -z "$PROFILE" ] && [ -f "$VIBE_HOME/.vibe-profile" ]; then PROFILE="$(tr -d '[:space:]' < "$VIBE_HOME/.vibe-profile")"; fi
if [ -z "$PROFILE" ]; then PROFILE="desktop"; fi
case "$PROFILE" in
  all|desktop|cli) ;;
  web) echo "ERREUR : --profile web : profil serveur (synchro compte cote Mistral), jamais importe en local." >&2; exit 1 ;;
  *) echo "ERREUR : profil inconnu : $PROFILE (attendu : all|desktop|cli)" >&2; exit 1 ;;
esac
CLONE_DIR="${POSITIONAL[0]:-$HOME/vibe-config}"
HOME_PATH="$HOME"
echo "Profil de surface retenu : $PROFILE"

# Preconditions : depot complet
[ -d "$CLONE_DIR" ] || { echo "ERREUR : depot introuvable : $CLONE_DIR" >&2; exit 1; }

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

untpl() {
  sed -e "s|__USERPROFILE_ESC__|$HOME_PATH|g" \
      -e "s|__USERPROFILE__|$HOME_PATH|g" \
      -e "s|__USERPROFILE_FWD__|$HOME_PATH|g"
}

copy_templated() {
  src="$1"; dest="$2"
  if [ ! -f "$src" ]; then echo "ERREUR : fichier source absent : $src (variante Linux du manifest.toml ? clone incomplet ?)" >&2; exit 1; fi
  mkdir -p "$(dirname "$dest")"
  if [ -f "$dest" ] && [ ! -f "$dest.pre-import.bak" ]; then
    cp "$dest" "$dest.pre-import.bak"
  fi
  untpl < "$src" > "$dest"
}

# Fichiers top-level : variante Linux du depot -> nom deploye, pilote par manifest.toml.
# Filtre par profil de surface : une entree profile = "all" ou = $PROFILE est importee.
i=1; n="$(mf_rows file)"
while [ "$i" -le "$n" ]; do
  rel="$(mf_get file "$i" linux)"
  dest="$(mf_get file "$i" dest)"
  tplf="$(mf_get file "$i" tpl)"
  prof="$(mf_get file "$i" profile)"; [ -z "$prof" ] && prof="all"
  if [ "$prof" != "all" ] && [ "$prof" != "$PROFILE" ]; then
    echo "SKIP (profile=$prof != $PROFILE) : $rel -> $dest"
    i=$((i + 1)); continue
  fi
  if [ ! -f "$CLONE_DIR/$rel" ]; then echo "ERREUR : fichier source absent : $CLONE_DIR/$rel (variante Linux du manifest.toml)" >&2; exit 1; fi
  if [ "$tplf" = "0" ]; then
    mkdir -p "$(dirname "$VIBE_HOME/$dest")"
    cp "$CLONE_DIR/$rel" "$VIBE_HOME/$dest"
  else
    copy_templated "$CLONE_DIR/$rel" "$VIBE_HOME/$dest"
  fi
  i=$((i + 1))
done

# hooks/ : TOUS les fichiers top-level du depot (la liste [[hook]] du manifeste ne pilote que verify)
[ -d "$CLONE_DIR/hooks" ] || { echo "ERREUR : repertoire hooks/ absent du depot : $CLONE_DIR/hooks (clone incomplet ?)" >&2; exit 1; }
for f in "$CLONE_DIR"/hooks/*; do
  [ -f "$f" ] || continue
  copy_templated "$f" "$VIBE_HOME/hooks/$(basename "$f")"
done

# Rendre les scripts hooks executables (le depot GitHub ne conserve pas le bit exec via l'API)
chmod +x "$VIBE_HOME"/hooks/*.sh 2>/dev/null || true

# Repertoires copies en binaire (recursif), pilotes par manifest.toml, filtres par profil
i=1; n="$(mf_rows dir)"
while [ "$i" -le "$n" ]; do
  rel="$(mf_get dir "$i" path)"
  prof="$(mf_get dir "$i" profile)"; [ -z "$prof" ] && prof="all"
  if [ "$prof" != "all" ] && [ "$prof" != "$PROFILE" ]; then
    echo "SKIP (profile=$prof != $PROFILE) : $rel"
    i=$((i + 1)); continue
  fi
  src="$CLONE_DIR/$rel"; dst="$VIBE_HOME/$rel"
  if [ ! -d "$src" ]; then echo "ATTENTION : repertoire absent du depot, ignore : $src"; i=$((i + 1)); continue; fi
  if [ -z "$(ls -A "$src" 2>/dev/null)" ]; then echo "ATTENTION : repertoire vide, ignore : $src"; i=$((i + 1)); continue; fi
  mkdir -p "$dst"
  cp -a "$src"/. "$dst"/
  i=$((i + 1))
done

# Persiste le profil de surface pour les imports suivants
mkdir -p "$VIBE_HOME"
printf '%s\n' "$PROFILE" > "$VIBE_HOME/.vibe-profile"

echo "Import termine dans $VIBE_HOME (profil: $PROFILE, backups: *.pre-import.bak). Lance Vibe ou /reload."
