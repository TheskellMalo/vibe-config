#!/bin/bash
# verify-import.sh - Pendant Linux/macOS de scripts/verify-import.ps1.
# Verifie l'encodage de vibe-config avant (pre : depot source) et apres (post : ~/.vibe) import.
# Fichiers et drapeaux pilotes par manifest.toml (source unique de verite, cf. racine du depot).
# Regles : UTF-8 sans BOM, UTF-8 strict, placeholders __USERPROFILE* selon les drapeaux du
# manifeste (ph_pre dans le depot - variantes -linux, ph_post dans ~/.vibe), aucun mojibake cp1252.
# ui_startup_config.json est exemptee du controle mojibake : cache UI regenere par l'app (moj = 0).
# Resolution du manifeste : <depot>/manifest.toml, sinon celui du clone hebergeant ce script
# ($(dirname $0)/..). Le manifeste n'est PAS deploye dans ~/.vibe.
# Usage :
#   bash scripts/verify-import.sh pre  [--profile X] <chemin-du-depot>   # depot source (variantes -linux)
#   bash scripts/verify-import.sh post [--profile X] [<VIBE_HOME>]        # ~/.vibe apres import
#   bash scripts/verify-import.sh both [--profile X] <depot> [<VIBE_HOME>] # les deux (defaut)
#   --profile : en post, seules les entrees de ce profil sont verifiees (les autres ne sont
#   pas deployees). Defaut : $VIBE_PROFILE, sinon $VIBE_HOME/.vibe-profile, sinon "desktop".
#   En pre, tout le depot est verifie (tous profils confondus).
# Sortie : une ligne OK/FAIL par fichier + resume ; exit 0 si tout est OK, 1 sinon.

set -euo pipefail
MODE="${1:-both}"
REPO=""
VIBE_HOME="$HOME/.vibe"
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
MODE="${POSITIONAL[0]:-both}"
if [ "$MODE" = "post" ]; then
  VIBE_HOME="${POSITIONAL[1]:-$VIBE_HOME}"
else
  REPO="${POSITIONAL[1]:-}"
  VIBE_HOME="${POSITIONAL[2]:-$VIBE_HOME}"
fi
if [ -z "${PROFILE:-}" ] && [ -n "${VIBE_PROFILE:-}" ]; then PROFILE="$VIBE_PROFILE"; fi
if [ -z "${PROFILE:-}" ] && [ -f "$VIBE_HOME/.vibe-profile" ]; then PROFILE="$(tr -d '[:space:]' < "$VIBE_HOME/.vibe-profile")"; fi
if [ -z "${PROFILE:-}" ]; then PROFILE="desktop"; fi
FAILURES=0
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Profil de surface : $PROFILE (pre : tout le depot ; post : entrees du profil uniquement)"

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

# manifeste : celui du depot vise, sinon celui du clone hebergeant ce script
MF_SRC=""
if [ -n "$REPO" ] && [ -f "$REPO/manifest.toml" ]; then
  MF_SRC="$REPO/manifest.toml"
else
  MF_SRC="$SCRIPT_DIR/../manifest.toml"
fi
mf_open "$MF_SRC"

# marqueurs mojibake (octets bruts) : e-accents, a/i/o/u accents, c-cedille, puis tiret/apostrophe typographique
MOJ1="$(printf '\xc3\x83\xc2\xa9')"
MOJ2="$(printf '\xc3\x83\xc2\xa8')"
MOJ3="$(printf '\xc3\x83\xc2\xa0')"
MOJ4="$(printf '\xc3\x83\xc2\xaa')"
MOJ5="$(printf '\xc3\x83\xc2\xaf')"
MOJ6="$(printf '\xc3\x83\xc2\xbb')"
MOJ7="$(printf '\xc3\x83\xc2\xb9')"
MOJ8="$(printf '\xc3\x83\xc2\xa7')"
MOJ9="$(printf '\xc3\x83\xc2\xb4')"
MOJ10="$(printf '\xc3\x83\xc2\xae')"
MOJ11="$(printf '\xc3\xa2\xe2\x82\xac')"

has_pattern() { # fichier motif-brut -> code retour 0 si present
  LC_ALL=C grep -a -q -F -- "$2" "$1" 2>/dev/null
}

# check_file label chemin placeholdersAttendus(0/1) verifMojibake(0/1)
check_file() {
  label="$1"; path="$2"; ph_expected="$3"; check_moj="$4"
  if [ ! -f "$path" ]; then
    echo "FAIL $label : ABSENT ($path)"
    FAILURES=$((FAILURES + 1))
    return
  fi
  problems=""
  head3="$(head -c 3 "$path" | od -An -tx1 | tr -d ' \n')"
  if [ "$head3" = "efbbbf" ]; then problems="${problems}BOM UTF-8 en tete (tomllib le rejette) ; "; fi
  head2="$(head -c 2 "$path" | od -An -tx1 | tr -d ' \n')"
  if [ "$head2" = "fffe" ]; then problems="${problems}BOM UTF-16 (FF FE) ; "; fi
  if command -v iconv >/dev/null 2>&1; then
    if ! iconv -f UTF-8 -t UTF-8 "$path" >/dev/null 2>&1; then problems="${problems}UTF-8 invalide ; "; fi
  fi
  if has_pattern "$path" "__USERPROFILE"; then
    if [ "$ph_expected" = "0" ]; then problems="${problems}placeholders __USERPROFILE* restants ; "; fi
  else
    if [ "$ph_expected" = "1" ]; then problems="${problems}placeholders __USERPROFILE* absents (fichier detemple ?) ; "; fi
  fi
  if [ "$check_moj" = "1" ]; then
    for pat in "$MOJ1" "$MOJ2" "$MOJ3" "$MOJ4" "$MOJ5" "$MOJ6" "$MOJ7" "$MOJ8" "$MOJ9" "$MOJ10" "$MOJ11"; do
      if has_pattern "$path" "$pat"; then
        problems="${problems}mojibake cp1252 detecte (accents double-encodes, voir README regles d'encodage) ; "
        break
      fi
    done
  fi
  if [ -n "$problems" ]; then
    echo "FAIL $label : $problems"
    FAILURES=$((FAILURES + 1))
  else
    echo "OK   $label ($(wc -c < "$path") octets)"
  fi
}

if [ "$MODE" = "pre" ] || [ "$MODE" = "both" ]; then
  if [ -z "$REPO" ]; then
    echo "PRE IGNORE : chemin du depot absent (usage : verify-import.sh pre <chemin-du-depot>)"
  elif [ ! -d "$REPO" ]; then
    echo "ERREUR : depot introuvable : $REPO" >&2
    FAILURES=$((FAILURES + 1))
  else
    echo "=== PRE : depot source ($REPO) ==="
    # variantes Linux/macOS du manifeste ; le manifeste lui-meme est aussi controle
    check_file "manifest.toml" "$MF_SRC" 2 1 || true
    i=1; n="$(mf_rows file)"
    while [ "$i" -le "$n" ]; do
      rel="$(mf_get file "$i" linux)"
      ph="$(mf_get file "$i" ph_pre)"
      mj="$(mf_get file "$i" moj)"
      check_file "repo/$rel" "$REPO/$rel" "$ph" "$mj" || true
      i=$((i + 1))
    done
    # surcouches des profils (profiles/*) : controlees aussi en pre
    if [ -d "$REPO/profiles" ]; then
      while IFS= read -r f; do
        check_file "repo/$f" "$REPO/$f" 2 1 || true
      done < <(find "$REPO/profiles" -type f | sed "s|^$REPO/||")
    fi
    i=1; n="$(mf_rows hook)"
    while [ "$i" -le "$n" ]; do
      h="$(mf_get hook "$i" name)"
      ph="$(mf_get hook "$i" ph_pre)"
      mj="$(mf_get hook "$i" moj)"
      check_file "repo/hooks/$h" "$REPO/hooks/$h" "$ph" "$mj" || true
      i=$((i + 1))
    done
  fi
fi

if [ "$MODE" = "post" ] || [ "$MODE" = "both" ]; then
  echo "=== POST : ~/.vibe ($VIBE_HOME) apres import (profil $PROFILE) ==="
  i=1; n="$(mf_rows file)"
  while [ "$i" -le "$n" ]; do
    d="$(mf_get file "$i" dest)"
    ph="$(mf_get file "$i" ph_post)"
    mj="$(mf_get file "$i" moj)"
    prof="$(mf_get file "$i" profile)"; [ -z "$prof" ] && prof="all"
    if [ "$prof" != "all" ] && [ "$prof" != "$PROFILE" ]; then
      echo "SKIP (profile=$prof != $PROFILE) : $d"
      i=$((i + 1)); continue
    fi
    check_file "vibe/$d" "$VIBE_HOME/$d" "$ph" "$mj" || true
    i=$((i + 1))
  done
  i=1; n="$(mf_rows hook)"
  while [ "$i" -le "$n" ]; do
    h="$(mf_get hook "$i" name)"
    ph="$(mf_get hook "$i" ph_post)"
    mj="$(mf_get hook "$i" moj)"
    prof="$(mf_get hook "$i" profile)"; [ -z "$prof" ] && prof="all"
    if [ "$prof" != "all" ] && [ "$prof" != "$PROFILE" ]; then
      echo "SKIP (profile=$prof != $PROFILE) : hooks/$h"
      i=$((i + 1)); continue
    fi
    check_file "vibe/hooks/$h" "$VIBE_HOME/hooks/$h" "$ph" "$mj" || true
    i=$((i + 1))
  done
fi

if [ "$FAILURES" -gt 0 ]; then
  echo "RESULTAT : $FAILURES fichier(s) en echec. Corriger avant de continuer (README, regles d'encodage)."
  exit 1
fi
echo "RESULTAT : tous les controles sont OK."
exit 0
