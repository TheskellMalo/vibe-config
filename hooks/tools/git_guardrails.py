#!/usr/bin/env python3
# GitGuardrails (pre_tool) — bloque les commandes git dangereuses avant exécution.
# Équivalence Vibe du skill git-guardrails-vibe : un vrai hook pre_tool strict,
# pas une règle probabiliste dans les instructions.
#
# Commandes bloquées : push --force, reset --hard, clean -f, branch -D, etc.
# Fail open : toute erreur -> exit 0 sans sortie.
import json
import re
import sys

# Commandes git dangereuses : regex -> message de blocage
DANGEROUS = [
    (r"\bpush\b.*--force|\bpush\b.*-f\b", "git push --force est bloque : reecriture d'historique distante interdite"),
    (r"\breset\b.*--hard", "git reset --hard est bloque : destruction de changements locaux interdite"),
    (r"\bclean\b.*-f\b|\bclean\b.*--force", "git clean -f est bloque : suppression de fichiers non suivis interdite"),
    (r"\bbranch\b.*-D\b", "git branch -D est bloque : suppression de branche non mergee interdite"),
    (r"\bpush\b.*--mirror", "git push --mirror est bloque : synchronisation destructive interdite"),
    (r"\bfilter-branch\b|\bfilter-repo\b", "git filter-branch/filter-repo est bloque : reecriture d'historique interdite"),
]


def main():
    try:
        raw = sys.stdin.read()
        if not raw.strip():
            sys.exit(0)
        payload = json.loads(raw)
    except Exception:
        sys.exit(0)  # fail open

    # Extraire la commande de l'appel d'outil
    tool_input = payload.get("tool_input", {})
    command = tool_input.get("command", "")
    if not command:
        sys.exit(0)

    # Vérifier si c'est une commande git dangereuse
    for pattern, message in DANGEROUS:
        if re.search(pattern, command, re.IGNORECASE):
            result = {
                "decision": "block",
                "reason": message,
            }
            print(json.dumps(result))
            sys.exit(0)

    # Commande sûre : laisser passer (pas de sortie = autoriser)
    sys.exit(0)


if __name__ == "__main__":
    main()
