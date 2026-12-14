#!/usr/bin/env python3
"""TokenOPT Trim hook (post_tool) — adaptation Vibe du 'read less' (trim-2) de caveman.

Lit le payload JSON du hook sur stdin. Si tool_output_text depasse le seuil,
repond {"decision":"deny","reason": <texte compresse>} : pour un hook post_tool,
deny remplace tool_output_text par reason (voir skill vibe:vibe, wire protocol).
Passe sans rien dire (exit 0, stdout vide) si le texte est court ou absent.
Ne bloque jamais : toute erreur -> exit 0 sans sortie (fail open).
"""
import json
import os
import sys

try:
    sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
    from tokenopt_trim_lib import trim_text  # noqa: E402
except Exception:
    trim_text = None  # fail open : sans la lib, on ne touche a rien


def main():
    try:
        raw = sys.stdin.read()
        if not raw.strip():
            return
        data = json.loads(raw)
        if not isinstance(data, dict):
            return
        if trim_text is None:
            return
        text = data.get("tool_output_text")
        compressed = trim_text(text)
        if compressed is None:
            return
        sys.stdout.write(json.dumps({"decision": "deny", "reason": compressed}))
    except Exception:
        # fail open : jamais bloquer le pipeline de hooks
        return


if __name__ == "__main__":
    main()
