#!/bin/bash
# GitGuardrails (pre_tool) — wrapper bash pour hooks/tools/git_guardrails.py
# Fail open : toute erreur -> exit 0 sans sortie.
python3 "$(dirname "$0")/tools/git_guardrails.py" 2>/dev/null
exit 0
