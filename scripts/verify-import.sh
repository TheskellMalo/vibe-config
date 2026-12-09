#!/bin/bash
# verify-import.sh - Pendant Linux/macOS de scripts/verify-import.ps1.
# Verifie l'encodage de vibe-config avant (pre : depot source) et apres (post : ~/.vibe) import.
# Regles : UTF-8 sans BOM, UTF-8 strict, placeholders __USERPROFILE* attendus dans
# config-linux.toml et hooks-linux.toml du depot (optionnels dans hooks/*), interdits dans
# ~/.vibe apres import, aucun mojibake cp1252 (accents double-encodes).
# ui_startup_config.json est exemptee du controle mojibake : cache UI regenere par l'app.
# Usage :
#   bash scripts/verify-import.sh pre  <chemin-du-depot>                  # depot source (variantes -linux)
#   bash scripts/verify-import.sh post [<VIBE_HOME>]                      # ~/.vibe apres import
#   bash scripts/verify-import.sh both <chemin-du-depot> [<VIBE_HOME>]    # les deux (defaut)
# Sortie : une ligne OK/FAIL par fichier + resume ; exit 0 si tout est OK, 1 sinon.

set -u
MODE="${1:-both}"
REPO=""
VIBE_HOME="$HOME/.vibe"
if [ "$MODE" = "post" ]; then
  VIBE_HOME="${2:-$VIBE_HOME}"
else
  REPO="${2:-}"
  VIBE_HOME="${3:-$VIBE_HOME}"
fi
FAILURES=0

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
  else
    echo "=== PRE : depot source ($REPO) ==="
    # variantes Linux/macOS ; placeholders attendus dans config-linux.toml et hooks-linux.toml
    check_file "repo/AGENTS.md"               "$REPO/AGENTS.md"                0 1
    check_file "repo/config-linux.toml"       "$REPO/config-linux.toml"        1 1
    check_file "repo/hooks-linux.toml"        "$REPO/hooks-linux.toml"         1 1
    check_file "repo/ui_startup_config.json"  "$REPO/ui_startup_config.json"   0 0
    check_file "repo/trusted_folders.toml"    "$REPO/trusted_folders.toml"     0 1
    for f in patterns.txt token-optimization.sh token-optimization.md token-optimization.ps1 README.md; do
      check_file "repo/hooks/$f" "$REPO/hooks/$f" 2 1
    done
  fi
fi

if [ "$MODE" = "post" ] || [ "$MODE" = "both" ]; then
  echo "=== POST : ~/.vibe ($VIBE_HOME) apres import ==="
  check_file "vibe/AGENTS.md"               "$VIBE_HOME/AGENTS.md"               0 1
  check_file "vibe/config.toml"             "$VIBE_HOME/config.toml"             0 1
  check_file "vibe/hooks.toml"              "$VIBE_HOME/hooks.toml"              0 1
  check_file "vibe/ui_startup_config.json"  "$VIBE_HOME/ui_startup_config.json"  0 0
  check_file "vibe/trusted_folders.toml"    "$VIBE_HOME/trusted_folders.toml"    0 1
  for f in patterns.txt token-optimization.sh token-optimization.md token-optimization.ps1 README.md; do
    check_file "vibe/hooks/$f" "$VIBE_HOME/hooks/$f" 0 1
  done
fi

if [ "$FAILURES" -gt 0 ]; then
  echo "RESULTAT : $FAILURES fichier(s) en echec. Corriger avant de continuer (README, regles d'encodage)."
  exit 1
fi
echo "RESULTAT : tous les controles sont OK."
exit 0
