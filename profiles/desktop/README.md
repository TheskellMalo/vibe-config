# Profil `desktop` — Vibe Desktop (Local Code / Work local)

Surcouche de la racine pour Vibe Desktop. Contient uniquement ce que Desktop ajoute :

- `ui_startup_config.json` — cache UI de démarrage de l'app Desktop (déployé comme
  `ui_startup_config.json` dans `~/.vibe`) ;
- `hooks-windows-wsl.toml` — variante WSL de `hooks.toml` (choisie comme source de
  `hooks.toml` à l'import quand `wsl.exe` est présent et profil = desktop).

Sélection : `import-vibe-config.ps1 -Profile desktop` (défaut), ou `VIBE_PROFILE=desktop`.
Le choix est persisté dans `~/.vibe/.vibe-profile`.
