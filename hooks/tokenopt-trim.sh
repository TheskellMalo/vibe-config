#!/bin/bash
# TokenOPT Trim hook (post_tool) — adaptation Vibe du 'read less' (trim-2) de caveman.
# Compresse tool_output_text au-dela du seuil (voir tools/tokenopt_trim_lib.py) pour reduire
# les tokens d'input. Toute la logique est dans tools/tokenopt_trim.py.
# Fail open : aucune sortie si le texte est court, absent ou si le payload est invalide.
exec python3 "$(dirname "$(readlink -f "$0")")/tools/tokenopt_trim.py"
