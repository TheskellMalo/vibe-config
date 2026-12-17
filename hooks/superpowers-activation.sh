#!/bin/bash
# SuperpowersActivation hook (pre_agent) — injecte using-superpowers-vibe à chaque
# tour de session (équivalence Vibe du hook SessionStart de obra/superpowers).
# Fail open : aucune sortie si payload invalide ou erreur interne.
exec python3 "$(dirname "$(readlink -f "$0")")/tools/superpowers_activation.py"
