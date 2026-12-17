#!/usr/bin/env python3
# SuperpowersActivation (pre_agent) — équivalence Vibe du hook SessionStart de
# obra/superpowers @ 522986d (hooks/session-start) : dans Claude Code, ce hook
# injecte le contenu complet de la skill "using-superpowers" à chaque démarrage
# de session (matcher: startup|clear|compact), garantissant que l'agent connaît
# toujours le système de skills et l'applique systématiquement.
#
# Dans Vibe : ce hook pre_agent injecte le SKILL.md de using-superpowers-vibe
# en additional_context à chaque nouveau tour de session (pas seulement au
# premier), pour que la règle « charge une skill avant toute action » reste
# active tout au long de la session. L'injection est idempotente par session.
#
# Fail open : toute erreur -> exit 0 sans aucune sortie.
import json
import os
import sys

HERE = os.path.dirname(os.path.realpath(__file__))   # ~/.vibe/hooks/tools
HOOKS = os.path.dirname(HERE)                        # ~/.vibe/hooks
VIBE = os.path.dirname(HOOKS)                        # ~/.vibe
SKILLS = os.path.join(VIBE, "skills")
STATE_DIR = os.path.join(HOOKS, ".state")

SUPERPOWERS_SKILL = "using-superpowers-vibe"

# Marqueur pour éviter la double injection dans le même tour
MARKER = "[SuperpowersActivation]"


def load_state(session_id):
    try:
        with open(os.path.join(STATE_DIR, "superpowers_" + session_id + ".json"), encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {"injected_turns": []}


def save_state(session_id, state):
    try:
        os.makedirs(STATE_DIR, exist_ok=True)
        tmp = os.path.join(STATE_DIR, "superpowers_" + session_id + ".json.tmp")
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(state, f)
        os.replace(tmp, os.path.join(STATE_DIR, "superpowers_" + session_id + ".json"))
    except Exception:
        pass


def skill_md(name):
    try:
        with open(os.path.join(SKILLS, name, "SKILL.md"), encoding="utf-8") as f:
            return f.read()
    except Exception:
        return None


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
    session_id = payload.get("session_id") or "default"
    turn_id = payload.get("turn_id") or payload.get("message_id") or "0"

    md = skill_md(SUPERPOWERS_SKILL)
    if not md:
        return  # skill absente, fail open

    state = load_state(session_id)
    injected = state.get("injected_turns", [])

    # Injecte à chaque tour (pas seulement au premier) pour maintenir la règle
    # active, mais évite la double injection dans le même tour
    if turn_id in injected:
        return

    # Limite le state à 100 entrées pour ne pas grossir indéfiniment
    if len(injected) > 100:
        injected = injected[-50:]
    injected.append(turn_id)
    state["injected_turns"] = injected
    save_state(session_id, state)

    emit("%s Rappel système (équivalent Vibe du hook SessionStart de obra/superpowers) : "
         "la skill « %s » est active pour cette session. Applique sa règle principale : "
         "charge toute skill pertinente AVANT de répondre ou d'agir, y compris pour les "
         "questions de clarification. Ne rationalise pas pour esquiver une skill.\n\n%s"
         % (MARKER, SUPERPOWERS_SKILL, md))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass  # fail open
    sys.exit(0)
