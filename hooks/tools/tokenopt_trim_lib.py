#!/usr/bin/env python3
"""Compression des sorties d'outils — adaptation Vibe du 'read less' (trim-2) de caveman.

trim_text(text) renvoie None si rien a compresser (texte court, JSON valide, ou
compression qui n'allongerait pas), sinon la version compressee :
tete + lignes decisives du milieu (40 premieres + 40 dernieres : erreurs, warnings,
rc != 0, chemins) + queue, lignes tronquees individuellement, avec un marqueur.
Regle d'or : la sortie compressee est toujours strictement plus courte que l'entree.
"""
import json
import re

SEUIL = 4000          # caracteres au-dessus desquels on compresse
HEAD = 30             # lignes conservees en tete
TAIL = 15             # lignes conservees en queue
MID_HEAD = 40          # lignes decisives conservees parmi les premieres du milieu
MID_TAIL = 40          # lignes decisives conservees parmi les dernieres du milieu
LINE_CAP = 4000       # caracteres max par ligne conservee (tronquee debut+fin)

RE_IMPORTANT = re.compile(
    r"(?i)(error|\berr\b|fail|exception|traceback|warning|\bwarn\b|denied|refused|"
    r"fatal|panic|assert|timeout|timed?\s*out|not found|permission denied|"
    r"no such file|introuvable|erreur|echec|avertissement|critical|"
    r"returncode\"?\s*[:=]\s*[1-9]|\"returncode\":\s*[1-9]|rc=[1-9]|exit code [1-9])"
)
RE_CHEMIN = re.compile(
    r"[A-Za-z]:\\|/[A-Za-z0-9_.-]+/|\.(py|js|ts|tsx|jsx|mjs|cjs|sh|ps1|bat|cmd|md|json|toml|"
    r"yaml|yml|csv|txt|log|xml|html|css|go|rs|java|c|cpp|h|sql|env)\b"
)


def _ligne_decisive(l):
    return bool(RE_IMPORTANT.search(l) or RE_CHEMIN.search(l))


def _cap_ligne(l):
    if len(l) <= LINE_CAP:
        return l
    half = LINE_CAP // 2
    return l[:half] + f" ...[ligne tronquee {len(l)}->{LINE_CAP} cars]... " + l[-half:]


def _est_json_valide(text):
    s = text.strip()
    if not s or s[0] not in "{[":
        return False
    try:
        json.loads(text)
        return True
    except Exception:
        return False


def trim_text(text):
    """Retourne None si rien a compresser, sinon le texte compresse (str), toujours
    strictement plus court que l'entree."""
    if not isinstance(text, str) or len(text) <= SEUIL:
        return None
    if _est_json_valide(text):
        # JSON structure valide : on ne le tronque jamais (risque de casse)
        return None
    n_bytes = len(text)
    lignes = text.splitlines()
    n = len(lignes)
    if n == 1:
        half = LINE_CAP // 2
        out = (
            text[:half]
            + f"\n... [tokenopt-trim] ligne unique de {n_bytes} octets tronquee ...\n"
            + text[-half:]
        )
        return out if len(out) < n_bytes else None
    if n <= HEAD + TAIL:
        # tete+queue couvriraient tout : compresser n'aurait aucun gain
        return None
    head = [_cap_ligne(l) for l in lignes[:HEAD]]
    tail = [_cap_ligne(l) for l in lignes[n - TAIL:]]
    mid_src = lignes[HEAD:n - TAIL]
    dec = [l for l in mid_src if _ligne_decisive(l)]
    if len(dec) <= MID_HEAD + MID_TAIL:
        mid = [_cap_ligne(l) for l in dec]
    else:
        mid = [_cap_ligne(l) for l in dec[:MID_HEAD] + dec[-MID_TAIL:]]
    marqueur = (
        f"... [tokenopt-trim] {n} lignes compressees ({n_bytes} octets). Conserves : "
        f"debut, fin, erreurs/warnings/rc!=0/chemins (40+40 du milieu). "
        f"Original : relancer la commande ou relire la source (offset/limit). ..."
    )
    parts = head + [marqueur]
    if mid:
        parts += ["--- lignes decisives du milieu ---"] + mid + ["--- fin milieu ---"]
    parts += tail
    out = "\n".join(parts)
    return out if len(out) < n_bytes else None
