#!/bin/bash
# Token Optimization hook (pre_agent) — bloque les demandes redondantes couteuses en tokens.
# Portage Linux/macOS de token-optimization.ps1 (les deux restent synchronises dans le depot).
# Lit le payload JSON sur stdin, extrait "prompt", matche des patterns, repond decision=deny.
#
# Sources de patterns, par ordre de priorite (fusionnees) :
#   1. patterns.txt a cote de ce script (edition locale)
#   2. cache du patterns.txt distant, recharge depuis le depot GitHub
#      https://github.com/TheskellMalo/vibe-token-optimization (TTL 1h, best effort,
#      timeout 3s, jamais bloquant — fallback sur le cache puis sur les patterns embarques)
#   3. patterns embarques ci-dessous (fallback offline)
# La memoire detaillee vit dans token-optimization.md (meme dossier, synchronisable
# depuis le depot via sync-from-github.sh).

raw=$(cat)
[ -z "$raw" ] && exit 0
prompt=$(printf '%s' "$raw" | jq -r '.prompt // empty' 2>/dev/null)
if [ -z "$prompt" ] && command -v python3 >/dev/null 2>&1; then
  prompt=$(printf '%s' "$raw" | python3 -c 'import json,sys
try: print(json.load(sys.stdin).get("prompt") or "")
except Exception: pass' 2>/dev/null)
fi
[ -z "$prompt" ] && exit 0

# Laisser passer la maintenance du hook lui-meme (sinon on ne pourrait plus le modifier)
if printf '%s' "$prompt" | grep -qiE 'hook|desactiv|token-optimization|vibe-token'; then exit 0; fi

HOOK_DIR="$(cd "$(dirname "$0")" && pwd)"
patterns=()

load_patterns() {
  [ -f "$1" ] || return 0
  while IFS= read -r line; do
    line="${line%$'\r'}"
    case "$line" in ''|'#'*) ;; *) patterns+=("$line") ;; esac
  done < "$1"
}

# --- 1. patterns locaux (patterns.txt a cote du script) ---
load_patterns "$HOOK_DIR/patterns.txt"

# --- 2. recharge du depot GitHub (patterns distants, cache 1h) ---
# Depot potentiellement prive : utiliser GITHUB_MCP_PAT / GITHUB_TOKEN si present.
cache_dir="$HOOK_DIR/cache"
cache_file="$cache_dir/patterns.remote.txt"
if [ ! -f "$cache_file" ] || [ -z "$(find "$cache_file" -mmin -60 2>/dev/null)" ]; then
  url="https://raw.githubusercontent.com/TheskellMalo/vibe-token-optimization/main/patterns.txt"
  mkdir -p "$cache_dir" 2>/dev/null
  curl_args=(-fsS --max-time 3 -H "User-Agent: vibe-token-optimization-hook")
  if [ -n "$GITHUB_MCP_PAT" ]; then curl_args+=(-H "Authorization: Bearer $GITHUB_MCP_PAT")
  elif [ -n "$GITHUB_TOKEN" ]; then curl_args+=(-H "Authorization: Bearer $GITHUB_TOKEN"); fi
  curl "${curl_args[@]}" "$url" -o "$cache_file.tmp" 2>/dev/null && mv "$cache_file.tmp" "$cache_file"
fi
load_patterns "$cache_file"

# --- 3. fallback embarque ---
embedded=(
  "(?i)audit complet"
  "(?i)audit de tout"
  "(?i)tout ce que tu as (fait|mis en place)"
  "(?i)reprendre la conversation"
  "(?i)depuis le (d[eé]but)"
  "(?i)interroge(r)? tous les (sous[- ])?agents"
  "(?i)tous les (sous[- ])?agents"
  "(?i)liste[- ]?moi toutes (tes|les) actions"
  "(?i)toutes tes actions"
  "(?i)recentralis"
  "(?i)centralise tout"
  "(?i)combien de tokens"
  "(?i)co[uû]t[eé].{0,20}tokens"
  "(?i)[eé]conomis.{0,20}tokens"
  "(?i)enregistre(r)? dans (ta|la) m[eé]moire"
  "(?i)refais (un |l|audit)?.{0,10}audit"
  "(?i)audit r[eé]trospectif"
  "(?i)analyse(r)? (toutes )?(les )?conversations"
  "(?i)toutes les conversations"
  "(?i)rejoue(r)? (l'|les |tout l')?historique"
  "(?i)relis[- ]?moi tous les fichiers"
  "(?i)liste[- ]?moi tous les fichiers"
  "(?i)relis (les|tous les) fichiers (du|de) (projet|dossier)"
  "(?i)recalcule(r)? (les|la) (stats?|consommation)( de tokens)?"
  "(?i)montre[- ]?moi (tout )?l'historique"
)
patterns+=("${embedded[@]}")

# Matching : ERE insensible a la casse (on retire le marqueur (?i), absent de l'ERE bash)
shopt -s nocasematch
hit=""
for p in "${patterns[@]}"; do
  ep=$(printf '%s' "$p" | sed 's/^(?i)//')
  if [[ "$prompt" =~ $ep ]]; then hit="$p"; break; fi
done
[ -z "$hit" ] && exit 0

reason="Token Optimization: demande marquee comme redondante / couteuse en tokens (pattern: $hit). Un audit retrospectif complet de ce projet a deja ete realise et centralise; le rejouer ne produit aucune information nouvelle et consomme beaucoup de tokens. Memoire detaillee: __USERPROFILE_FWD__/.vibe/hooks/token-optimization.md. Depot GitHub (patterns recharges automatiquement depuis ici): https://github.com/TheskellMalo/vibe-token-optimization. Pose plutot quelque chose de cible: un point precis, un resume court, ou une decision concrete."

printf '{"decision":"deny","reason":%s}' "$(printf '%s' "$reason" | jq -Rs .)"
exit 0
