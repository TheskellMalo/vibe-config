#!/bin/bash
# ConfigGuard hook (pre_agent) — valide la config ~/.vibe contre le schema officiel.
# Fail open : aucune sortie si payload invalide ou erreur interne.
exec python3 "$(dirname "$(readlink -f "$0")")/tools/config_guard.py"
