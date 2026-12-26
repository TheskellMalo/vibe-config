# Hooks ~/.vibe/hooks — état actuel (2026-12-15)

## Hooks actifs (déclarés dans ~/.vibe/hooks.toml)

- **ConfigGuard** (`pre_agent`) — validation de `~/.vibe/config.toml`.
- **SkillActivation** (`pre_agent`, ajouté 2026-12-15) — équivalence Vibe des hooks d'activation de skills des repos d'origine (ex. `caveman-mode-tracker.js` de JuliusBrussee/caveman) : détecte les déclencheurs dans le prompt (`caveman mode`, `poster`, `art algorithmique`, `charte graphique`, `design d'interface`…) et injecte le `SKILL.md` de la skill `*-vibe` concernée en `additional_context` (persiste toute la session, état dans `.state/<session_id>.json`). Désactivation : `stop caveman` / `mode normal`. Couvre `caveman-vibe`, `algorithmic-art-vibe`, `canvas-design-vibe`, `brand-guidelines-vibe`, `frontend-design-vibe`.

## Fichiers

- `tools/` — logique Python des hooks (`config_guard.py` pour ConfigGuard, `skill_activation.py` pour SkillActivation).

## Notes

- Vibe appelle les `.sh` via bash ; chemin sans espace grâce au symlink
  `/mnt/c/vibe-hooks` → `~/.vibe/hooks`. Les `.sh`/`.py` doivent rester en LF
  (un `.sh` en CRLF refuse de s'exécuter sous bash).
- Fail open partout : payload invalide → exit 0 sans sortie.
- Une modification de `hooks.toml` ne prend effet qu'à la **nouvelle session**.
