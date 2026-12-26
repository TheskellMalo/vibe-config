#!/usr/bin/env python3
# SkillActivation (pre_agent) — équivalence Vibe des hooks d'activation de skills
# des repos d'origine (ex. caveman-mode-tracker.js de JuliusBrussee/caveman :
# dans Claude Code, un hook JS + une slash command enclenchent le mode ;
# dans Vibe, ce hook pre_agent fait la même chose côté prompt utilisateur).
#
# Mécanisme : détecte les déclencheurs dans `prompt`, puis injecte un court
# pointeur en hook_specific_output.additional_context. Le modèle charge le
# SKILL.md via l'outil natif `skill`, ce qui évite une seconde copie du corps
# dans le contexte. État par session dans hooks/.state/<session_id>.json pour
# ne déclencher qu'une fois. Désactivation ("stop caveman", "mode
# normal"...) -> contexte de retrait. Fail open : toute erreur -> exit 0 sans
# aucune sortie.
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.realpath(__file__))   # ~/.vibe/hooks/tools
HOOKS = os.path.dirname(HERE)                        # ~/.vibe/hooks
VIBE = os.path.dirname(HOOKS)                        # ~/.vibe
SKILLS = os.path.join(VIBE, "skills")
STATE_DIR = os.path.join(HOOKS, ".state")

# Déclencheurs d'activation : regex (insensible à la casse) -> nom de skill.
# Issus des descriptions/frontmatter des skills converties
# (JuliusBrussee/caveman @ c5fea1e, anthropics/skills @ 8a1541c).
TRIGGERS = [
    (r"\bcaveman\b|\bmode\s+caveman\b|\btalk\s+like\s+caveman\b|\bparle\s+(?:\w+\s+){0,3}comme\s+(?:un\s+)?caveman\b|\bsois\s+(?:bref|terse)\b|\bsoyez\s+(?:bref|terse)\b|\bterse\b|\bless\s+tokens\b|\bmoins\s+de\s+tokens\b", "caveman-vibe"),
    (r"\bart\s+algorithmique\b|\bgenerative\s+art\b|\balgorithmic\s+art\b|\bflow\s*fields?\b|\bchamp\s+de\s+flux\b|\bparticles?\s+systems?\b|\bp5\.?js\b|\bgenerative\b", "algorithmic-art-vibe"),
    (r"\bposter\b|\baffiche\b|\bcanvas[-\s]?design\b|\bdesign\s+statique\b|\bprint\s+design\b|\bpiece\s+of\s+art\b|\bvisuel\s+statique\b", "canvas-design-vibe"),
    (r"\bbrand[-\s]?guidelines\b|\bcharte\s+graphique\b|\bthe\s?skell\b|\bidentit[eé]\s+visuelle\b|\bcouleurs\s+de\s+marque\b", "brand-guidelines-vibe"),
    (r"\bfrontend[-\s]?design\b|\bdesign\s+d['’]interface\b|\bui\s+design\b|\bdesign\s+ui\b|\bmaquette\b", "frontend-design-vibe"),
    # Ajout 2026-12-21 : documents fiscaux ou signaux « calcul » + « impôt » dans la même phrase.
    (r"\bfiches?\s+de\s+paie\b|\bbulletins?\s+de\s+salaire\b|\brelev[eé]s?\s+(?:de\s+situation\s+)?(?:are|france\s+travail)\b|\bfiche\s+d['’]imposition\b|\bcalcul(?:e|er|ons|ez)?\b[^.\n]{0,160}\bimp[oô]t\b|\bnet\s+(?:fiscal|imposable|social)\b|\bcase\s+1ap\b|\bd[eé]claration\s+de\s+revenus?\b|\ballocations?\s+ch[oô]mage\b", "analyse-dossiers-fiscaux"),
]
DEACTIVATE = r"\bstop\s+caveman\b|\bnormal\s+mode\b|\bmode\s+normal\b|\barr[eê]te(?:r)?\s+(?:le\s+)?(?:mode\s+)?caveman\b|\bretour\s+(?:en|au)\s+mode\s+normal\b"


def load_state(session_id):
    try:
        with open(os.path.join(STATE_DIR, session_id + ".json"), encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {"activated": [], "deactivated": []}


def save_state(session_id, state):
    try:
        os.makedirs(STATE_DIR, exist_ok=True)
        tmp = os.path.join(STATE_DIR, session_id + ".json.tmp")
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(state, f)
        os.replace(tmp, os.path.join(STATE_DIR, session_id + ".json"))
    except Exception:
        pass


def skill_exists(name):
    return os.path.isfile(os.path.join(SKILLS, name, "SKILL.md"))


def emit(context):
    sys.stdout.write(json.dumps(
        {"hook_specific_output": {"additional_context": context}}, ensure_ascii=False))
    sys.exit(0)


def main():
    try:
        payload = json.load(sys.stdin)
    except Exception:
        return  # fail open
    if payload.get("hook_event_name") != "pre_agent":
        return
    prompt = payload.get("prompt") or ""
    session_id = payload.get("session_id") or "default"
    if not prompt:
        return
    state = load_state(session_id)
    low = prompt.lower()

    # Désactivation explicite du mode caveman
    if re.search(DEACTIVATE, low):
        if "caveman-vibe" in state.get("activated", []) and "caveman-vibe" not in state.get("deactivated", []):
            state.setdefault("deactivated", []).append("caveman-vibe")
            save_state(session_id, state)
            emit("[SkillActivation] L'utilisateur a demandé l'arrêt du mode caveman. "
                 "Cesse d'appliquer les instructions de la skill « caveman-vibe » ; reviens au style de réponse normal.")
        return

    # Activation d'une skill par déclencheur
    for pattern, skill in TRIGGERS:
        if re.search(pattern, low):
            if skill in state.get("activated", []):
                return  # déjà activé dans cette session
            if not skill_exists(skill):
                return
            state.setdefault("activated", []).append(skill)
            save_state(session_id, state)
            fallback = os.path.join(SKILLS, skill, "SKILL.md")
            emit("[SkillActivation] Skill « %s » requise. Avant toute réponse ou action, "
                 "appelle l'outil `skill` avec name=\"%s\" et applique intégralement son contenu. "
                 "Si l'outil natif ne la connaît pas, lis %s avec read_file puis applique-le. "
                 "Le hook n'injecte pas le corps du SKILL.md : pas de duplication dans le contexte."
                 % (skill, skill, fallback))
            return


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass  # fail open
    sys.exit(0)
