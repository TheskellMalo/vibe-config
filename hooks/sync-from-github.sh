#!/bin/bash
# sync-from-github.sh — recharge le depot GitHub TheskellMalo/vibe-token-optimization
# dans le dossier local du hook (par defaut ~/.vibe/hooks/vibe-token-optimization),
# et copie patterns.txt a cote du hook pour que token-optimization.sh l'utilise.
# Portage Linux/macOS de sync-from-github.ps1.
#
# Usage : ./sync-from-github.sh [-d dossier-destination] [-h dossier-du-hook]
# Sans git : passe par l'API GitHub (liste des fichiers) + raw.githubusercontent.com.

while getopts "d:h:" opt; do
  case "$opt" in
    d) DEST="$OPTARG" ;;
    h) HOOK_DIR="$OPTARG" ;;
    *) echo "Usage: $0 [-d dest] [-h hookdir]" >&2; exit 1 ;;
  esac
done
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="${DEST:-$SCRIPT_DIR/vibe-token-optimization}"
HOOK_DIR="${HOOK_DIR:-$SCRIPT_DIR}"

REPO_OWNER="TheskellMalo"
REPO_NAME="vibe-token-optimization"
REPO_BRANCH="main"
# Depot potentiellement prive : utiliser GITHUB_MCP_PAT / GITHUB_TOKEN si present.
curl_args=(-fsS --max-time 15 -H "User-Agent: vibe-token-optimization-hook")
if [ -n "$GITHUB_MCP_PAT" ]; then curl_args+=(-H "Authorization: Bearer $GITHUB_MCP_PAT")
elif [ -n "$GITHUB_TOKEN" ]; then curl_args+=(-H "Authorization: Bearer $GITHUB_TOKEN"); fi

echo "Rechargement du depot https://github.com/$REPO_OWNER/$REPO_NAME ($REPO_BRANCH) -> $DEST"

tree_url="https://api.github.com/repos/$REPO_OWNER/$REPO_NAME/git/trees/$REPO_BRANCH?recursive=1"
if ! tree=$(curl "${curl_args[@]}" "$tree_url" 2>/dev/null); then
  echo "Sync impossible (offline ?). Le hook utilisera son cache local." >&2
  exit 0
fi
if printf '%s' "$tree" | jq -e '.truncated == true' >/dev/null 2>&1; then
  echo "AVERTISSEMENT: l'arbre GitHub est tronque (>1000 fichiers) : sync partielle." >&2
fi

mkdir -p "$DEST"
n=0
while IFS= read -r path; do
  [ -z "$path" ] && continue
  target_file="$DEST/$path"
  mkdir -p "$(dirname "$target_file")"
  if curl "${curl_args[@]}" "https://raw.githubusercontent.com/$REPO_OWNER/$REPO_NAME/$REPO_BRANCH/$path" -o "$target_file" 2>/dev/null; then
    n=$((n + 1))
  else
    echo "AVERTISSEMENT: echec du telechargement de $path" >&2
  fi
done < <(printf '%s' "$tree" | jq -r '.tree[] | select(.type == "blob") | .path')

echo "$n fichiers synchronises."

# Copie patterns.txt a cote du hook pour usage immediat
if [ -f "$DEST/patterns.txt" ]; then
  cp "$DEST/patterns.txt" "$HOOK_DIR/patterns.txt"
  echo "patterns.txt copie dans $HOOK_DIR"
fi
# Invalide le cache distant pour forcer le prochain rechargement depuis le depot a jour
rm -f "$HOOK_DIR/cache/patterns.remote.txt" 2>/dev/null
exit 0
