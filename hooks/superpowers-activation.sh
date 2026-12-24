#!/bin/bash
# SuperpowersActivation hook (pre_agent) — injecte using-superpowers-vibe au premier
# tour de session (une seule injection ; pas de réinjection après compaction).
# Fail open : aucune sortie si payload invalide ou erreur interne.
exec python3 "$(dirname "$(readlink -f "$0")")/tools/superpowers_activation.py"
