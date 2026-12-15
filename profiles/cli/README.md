# Profil `cli` — Vibe CLI (terminal, `vibe` / `vibe -p`)

Surcouche de la racine pour le Vibe CLI. Aujourd'hui identique au socle commun
(`profile = "all"` à la racine) : `config-linux.toml` et `hooks-linux.toml` servent
déjà de variantes Linux lues par le CLI.

Particularité documentée : en mode headless `vibe -p`, les hooks `pre_agent` ne
tournent pas (voir `knowledge/harness-vibe-adaptation/KNOWLEDGE.md`) — ne pas compter
sur `SkillActivation` dans les scripts CI lancés via `vibe -p`.

Sélection : `import-vibe-config.sh --profile cli` ou `VIBE_PROFILE=cli` (à poser dans
le profile du shell, ex. `~/.bashrc`), persistance dans `~/.vibe/.vibe-profile`.
