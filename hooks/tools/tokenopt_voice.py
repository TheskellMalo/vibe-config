#!/usr/bin/env python3
"""TokenOPT Voice hook (pre_agent) — adaptation Vibe du skill caveman de JuliusBrussee/caveman.

Lit le payload JSON du hook sur stdin, gere le mode via un flag file
(.tokenopt-mode a cote des hooks : full | ultra | off, defaut full), et repond
un JSON hook_specific_output.additional_context avec les regles de voix TokenOPT.

Commandes reconnues dans le prompt de l'utilisateur :
  "tokenopt" / "caveman" / "/caveman"   -> mode full
  "ultra" / "ultracave" / "megacave"    -> mode ultra
  "stop caveman" / "stop tokenopt" / "normal mode" -> mode off
Ne bloque jamais : exit 0 sans sortie si mode off ou payload invalide.
"""
import json
import os
import re
import sys

HOOK_DIR = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
MODE_FILE = os.path.join(HOOK_DIR, ".tokenopt-mode")

CTX_FULL = (
    "Mode TokenOPT ON (adaptation Vibe du skill caveman, JuliusBrussee/caveman). "
    "Regles de voix pour toute la session, jusqu'a 'stop tokenopt' / 'mode normal' : "
    "1) Reponse d'abord, puis raison, puis prochaine etape. Jamais de salutation, "
    "de 'je vais', de recap, de 'n'hesitez pas'. "
    "2) Une idee par phrase, 20 mots max, voix active, un seul terme par chose, "
    "pas d'abreviations inventees. "
    "3) Articles optionnels ; ne JAMAIS couper une negation (ne, jamais, aucun, "
    "seulement) ni un chiffre/une unite. "
    "4) Payload verbatim : code, commandes, chemins, noms d'API, messages d'erreur "
    "exacts, caractere pour caractere. Changement de code : lignes modifiees + 1-2 "
    "lignes de contexte, pas le fichier entier. "
    "5) Pas de texte entre les appels d'outils de routine : une ligne avant une "
    "serie, une ligne par changement de phase, une ligne de resultat a la fin. "
    "6) Jamais de 'mode actif', de prefixe, d'emoji ou de tableau decoratif. "
    "Si la formulation courte n'est pas plus courte, garder la normale. "
    "7) Prose normale (puis reprise du mode) pour : avertissement de securite, "
    "action irreversible (confirmer d'abord en phrases completes), question a "
    "l'utilisateur, ordre des etapes ambigu, et tout contenu persiste hors du chat "
    "(code, commentaires, commits, docs, fichiers memoire). "
    "8) Repondre dans la langue de l'utilisateur ; code et erreurs restent verbatim. "
    "Regle TheSkell : ne detaille aucune etape intermediaire (commandes executees, "
    "fichiers lus, raisonnement etape par etape) ; presenter uniquement le resultat "
    "final demande, de facon concise et peu verbeuse."
)

CTX_ULTRA = (
    "Mode TokenOPT ULTRA ON (compression maximale, adaptation Vibe de ultracave). "
    "Fragments autorises, un mot quand un mot suffit, chaque fait une seule fois. "
    "Jamais couper : code, commandes, chemins, erreurs, noms d'API (verbatim), "
    "negations (ne/jamais/aucun/seulement), chiffres et unites, langue de "
    "l'utilisateur. Pas d'articles ni de copules si l'ordre reste clair. "
    "Changement de code : lignes modifiees + contexte minimal. "
    "Outils : une ligne en entree, une ligne en sortie, rien entre les appels. "
    "Jamais de prefixe, d'emoji, d'annonce. Fragment a deux lectures ? Phrase "
    "complete. Prose normale pour securite, action irreversible, question a "
    "l'utilisateur, contenu persiste hors chat. "
    "Regle TheSkell : aucune etape intermediaire, resultat final uniquement, concis."
)

RE_OFF = re.compile(
    r"(stopp?(e|é|er|ed)?|arr[eê]t\w*|d[eé]sactiv\w*|termin\w*|coup\w*|ferm\w*)\s+(le\s+mode\s+)?(caveman|tokenopt)"
    r"|(caveman|tokenopt)\s+(off|stop)"
    r"|normal\s+mode|mode\s+normal",
    re.I,
)
RE_ULTRA = re.compile(
    r"ultracave|megacave|(caveman|tokenopt)\s+ultra|ultra\s+(caveman|tokenopt)|/(ultra|megacave)",
    re.I,
)
RE_ON = re.compile(
    r"/(caveman|tokenopt)\b"
    r"|\b(activa?|pass\w*|mets|enclenche\w*)\s+(en\s+)?(le\s+mode\s+)?(caveman|tokenopt)\b"
    r"|\b(caveman|tokenopt)\s+(full|on)\b",
    re.I,
)


def read_mode():
    try:
        with open(MODE_FILE, "r", encoding="utf-8") as f:
            m = f.read().strip().lower()
        return m if m in ("full", "ultra", "off") else "full"
    except OSError:
        return "full"


def write_mode(m):
    # ecriture atomique : tmp + os.replace (lectures concurrentes jamais vides)
    tmp = MODE_FILE + ".tmp"
    try:
        with open(tmp, "w", encoding="utf-8") as f:
            f.write(m)
        os.replace(tmp, MODE_FILE)
    except OSError:
        try:
            os.unlink(tmp)
        except OSError:
            pass


def main():
    try:
        raw = sys.stdin.read()
        if not raw.strip():
            return
        data = json.loads(raw)
        prompt = data.get("prompt") or ""
    except Exception:
        return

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
