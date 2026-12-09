#!/bin/bash
# Token Optimization hook (pre_agent) — bloque les demandes redondantes couteuses en tokens.
# Portage Linux/macOS de token-optimization.ps1 (les deux restent synchronises dans le depot).
# Lit le payload JSON sur stdin, extrait "prompt", matche des patterns, repond decision=deny.
#
# Sources de patterns (fusionnees) :
#   1. patterns.txt a cote de ce script (edition locale, source unique :
#      hooks/patterns.txt du depot vibe-config, deploye par import-vibe-config)
#   2. patterns embarques ci-dessous (fallback offline)
# La memoire detaillee vit dans token-optimization.md (meme dossier).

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

# --- 2. fallback embarque ---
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
  "(?i)rejoue?r? la (session|conversation)"
  "(?i)statistiques? de consommation"
  "(?i)rejoue?r? les journals?"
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

reason="Token Optimization: demande marquee comme redondante / couteuse en tokens (pattern: $hit). Un audit retrospectif complet de ce projet a deja ete realise et centralise; le rejouer ne produit aucune information nouvelle et consomme beaucoup de tokens. Memoire detaillee: __USERPROFILE_FWD__/.vibe/hooks/token-optimization.md. Patterns: ~/.vibe/hooks/patterns.txt (source unique : depot vibe-config). Pose plutot quelque chose de cible: un point precis, un resume court, ou une decision concrete."

printf '{"decision":"deny","reason":%s}' "$(printf '%s' "$reason" | jq -Rs .)"
exit 0
