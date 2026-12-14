#!/usr/bin/env python3
"""TokenOPT hook unifie (pre_agent) — fusion 2026-12-14 des anciens hooks
'Token Optimization' (blocage des demandes redondantes par patterns) et
'TokenOPT Voice' (gestion du mode + injection des regles de voix).

Ordre :
1. Blocage : si le prompt matche un pattern (patterns.txt a cote du hook,
   sinon fallback embarque ci-dessous) et ne contient pas de mot de maintenance
   (hook, desactiv, token-optimization, tokenopt) -> {"decision":"deny", ...}.
2. Sinon : gestion du mode (flag .tokenopt-mode : full/ultra/off) puis injection
   de {"hook_specific_output":{"additional_context": ...}} si le mode n'est pas off.

Fail open : toute erreur -> exit 0 sans sortie (jamais bloquer le pipeline).
"""
import json
import os
import re
import sys

try:
    sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
    from tokenopt_voice import CTX_FULL, CTX_ULTRA, RE_OFF, RE_ON, RE_ULTRA, read_mode, write_mode
except Exception:  # fail open : sans le module voix, on ne fait que le blocage
    CTX_FULL = CTX_ULTRA = None
    RE_OFF = RE_ON = RE_ULTRA = None
    def read_mode():
        return "full"
    def write_mode(m):
        pass

HERE = os.path.dirname(os.path.realpath(__file__))
HOOK_DIR = os.path.dirname(HERE)
PATTERNS_FILE = os.path.join(HOOK_DIR, "patterns.txt")

RE_BYPASS = re.compile(r"hook|d[eé]sactiv|token-optimization|vibe-token|tokenopt", re.I)

# Fallback embarque : miroir de patterns.txt (charge si le fichier est absent).
FALLBACK_PATTERNS = [
    r"audit complet",
    r"audit de tout",
    r"tout ce que tu as (fait|mis en place)",
    r"reprendre la conversation",
    r"depuis le (d[eé]but)",
    r"interroge(r)? tous les (sous[- ])?agents",
    r"tous les (sous[- ])?agents",
    r"liste[- ]?moi toutes (tes|les) actions",
    r"toutes tes actions",
    r"recentralis",
    r"centralise tout",
    r"combien de tokens",
    r"co[uû]t[eé].{0,20}tokens",
    r"[eé]conomis.{0,20}tokens",
    r"enregistre(r)? dans (ta|la) m[eé]moire",
    r"refais (un |l|audit)?.{0,10}audit",
    r"audit r[eé]trospectif",
    r"analyse(r)? (toutes )?(les )?conversations",
    r"toutes les conversations",
    r"rejoue(r)? (l'|les |tout l')?historique",
    r"rejoue?r? la (session|conversation)",
    r"relis[- ]?moi tous les fichiers",
    r"liste[- ]?moi tous les fichiers",
    r"relis (les|tous les) fichiers (du|de) (projet|dossier)",
    r"recalcule(r)? (les|la) (stats?|consommation)( de tokens)?",
    r"montre[- ]?moi (tout )?l'historique",
    r"statistiques? de consommation",
    r"rejoue?r? les journals?",
]

REASON = (
    "Demande marquee comme redondante / couteuse en tokens (pattern: {hit}). "
    "Un audit retrospectif complet de ce projet a deja ete realise et centralise ; "
    "le rejouer ne produit aucune information nouvelle et consomme beaucoup de tokens. "
    "Memoire (archive) : hooks/reports/archives-token-optimization/. "
    "Patterns editables : ~/.vibe/hooks/patterns.txt. "
    "Pose plutot quelque chose de cible : un point precis, un resume court, ou une decision concrete."
)


def load_patterns():
    """patterns.txt (source unique editable) + fallback embarque si absent."""
    pats = []
    try:
        with open(PATTERNS_FILE, "r", encoding="utf-8") as f:
            for line in f:
                line = line.rstrip("\r\n")
                if not line or line.lstrip().startswith("#"):
                    continue
                pats.append(re.sub(r"^\(\?i\)", "", line.strip()))
    except OSError:
        pass
    pats.extend(FALLBACK_PATTERNS)
    return pats


def deny_reason(prompt):
    """Raison de deny si le prompt matche un pattern de blocage, sinon None."""
    for p in load_patterns():
        try:
            if re.search(p, prompt, re.I):
                return REASON.format(hit=p)
        except re.error:
            continue  # pattern edite invalide : ignore (fail open)
    return None


def main():
    try:
        raw = sys.stdin.read()
        if not raw.strip():
            return
        data = json.loads(raw)
        if not isinstance(data, dict):
            return
        prompt = data.get("prompt") or ""
        if not prompt:
            # payload reel Vibe pre_agent : user_content = liste de blocs {"text": ...}
            uc = data.get("user_content")
            if isinstance(uc, str):
                prompt = uc
            elif isinstance(uc, list):
                prompt = "\n".join(str(b.get("text", "")) for b in uc if isinstance(b, dict))
    except Exception:
        return

    if isinstance(prompt, str) and prompt and not RE_BYPASS.search(prompt):
        reason = deny_reason(prompt)
        if reason:
            try:
                sys.stdout.write(json.dumps({"decision": "deny", "reason": reason}))
            except Exception:
                pass
            return

    # Pas de blocage : gestion du mode + injection des regles de voix
    # (prompt vide compris : injection quand meme, comportement de l'original).
    mode = read_mode()
    if isinstance(prompt, str) and prompt:
        if RE_OFF.search(prompt):
            write_mode("off")
            return
        if RE_ULTRA.search(prompt):
            write_mode("ultra")
            mode = "ultra"
        elif RE_ON.search(prompt):
            write_mode("full")
            mode = "full"

    if mode == "off":
        return
    ctx = CTX_ULTRA if mode == "ultra" else CTX_FULL
    try:
        sys.stdout.write(json.dumps({"hook_specific_output": {"additional_context": ctx}}))
    except Exception:
        pass  # fail open : BrokenPipe ou autre, jamais de sortie partielle invalide


if __name__ == "__main__":
    main()
