#!/bin/bash
# SkillActivation hook (pre_agent) — active les skills *-vibe par déclencheurs
# détectés dans le prompt utilisateur (équivalence Vibe des hooks d'activation
# des repos d'origine, ex. caveman-mode-tracker.js de JuliusBrussee/caveman).
# Fail open : aucune sortie si payload invalide ou erreur interne.
exec python3 "$(dirname "$(readlink -f "$0")")/tools/skill_activation.py"
