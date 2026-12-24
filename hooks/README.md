# Hooks ~/.vibe/hooks — état actuel (2026-12-24)

## Hooks actifs (déclarés dans ~/.vibe/hooks.toml)

- **ConfigGuard** (`pre_agent`) — validation de `~/.vibe/config.toml` contre le schema officiel + parse TOML/JSON + règles d'adaptation (CRLF .sh, frontmatter SKILL.md, py_compile). Invalide → avertissement en `additional_context`. Fail open.
- **SkillActivation** (`pre_agent`) — détecte les déclencheurs dans le prompt (`caveman mode`, `poster`, `art algorithmique`, `charte graphique`, `design d'interface`…) et injecte le `SKILL.md` de la skill `*-vibe` concernée en `additional_context` (persiste toute la session, état dans `.state/<session_id>.json`). Désactivation : `stop caveman` / `mode normal`. Couvre `caveman-vibe`, `algorithmic-art-vibe`, `canvas-design-vibe`, `brand-guidelines-vibe`, `frontend-design-vibe`.
- **SuperpowersActivation** (`pre_agent`) — équivalence Vibe du hook SessionStart de obra/superpowers : injecte `using-superpowers-vibe` en `additional_context` une seule fois par session (pas de réinjection après compaction). État dans `.state/superpowers_<session_id>.json`.
- **GitGuardrails** (`pre_tool`, match: `bash`, ajouté 2026-12-24) — réflexe de protection : bloque les commandes git dangereuses (`push --force`, `reset --hard`, `clean -f`, `branch -D`, `filter-branch`…) avant exécution. Équivalence Vibe du skill `git-guardrails-vibe` — un vrai hook mécanique, pas une règle probabiliste.

## Fichiers

- `tools/` — logique Python des hooks (`config_guard.py`, `skill_activation.py`, `superpowers_activation.py`, `git_guardrails.py`).
- `config-guard.sh`, `skill-activation.sh`, `superpowers-activation.sh`, `git-guardrails.sh` — wrappers bash (LF obligatoire, exécutables).

## Notes

- Vibe appelle les `.sh` via bash ; chemin sans espace grâce au symlink
  `/mnt/c/vibe-hooks` → `~/.vibe/hooks` (WSL) ou `$HOME` (Linux).
- Les `.sh`/`.py` doivent rester en LF (un `.sh` en CRLF refuse de s'exécuter sous bash).
- Fail open partout : payload invalide → exit 0 sans sortie.
- Une modification de `hooks.toml` ne prend effet qu'à la **nouvelle session**.
- En mode headless `vibe -p`, les hooks `pre_agent` ne tournent pas.
