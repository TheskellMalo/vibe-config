#!/bin/bash
# TokenOPT hook (pre_agent) — unifie depuis le 2026-12-14 (fusion des anciens hooks
# 'Token Optimization' + 'TokenOPT Voice') : 1) blocage des demandes redondantes
# (patterns.txt + fallback, bypass maintenance), 2) sinon injection des regles de
# voix selon le mode (.tokenopt-mode : full/ultra/off). Toute la logique :
# tools/tokenopt.py. Fail open : aucune sortie si payload invalide.
exec python3 "$(dirname "$(readlink -f "$0")")/tools/tokenopt.py"
