# IMPORT — configuration Vibe portable (`TheskellMalo/vibe-config`)

Ce dépôt miroir la partie **portable** de `~/.vibe`. Objectif : même config sur toutes les machines.

## ✅ Synchronisé (portable)

- `skills/` — 55 skills (source de vérité, v3 code mode)
- `config.toml`, `hooks.toml`, `hooks/` (fichiers top-level), `skills-registry-cache/store/`, `ui_startup_config.json`, `trusted_folders.toml`
- Les chemins machine sont des placeholders : `__USERPROFILE__` (antislash), `__USERPROFILE_ESC__` (antislash doublés, ex. littéraux JS/PS), `__USERPROFILE_FWD__` (slashs). L'import les remplace par le vrai `$env:USERPROFILE` de la machine.

## ⛔ Non synchronisé (volontairement)

| Chemin | Pourquoi |
|---|---|
| `connector_bootstrap_cache.json` (+ `.*.lock`) | **secrets d'authentification des connecteurs** — jamais poussé |
| `logs/`, `scratch/`, `active/`, `cache/`, `worktrees/`, `locks/` | état de session / machine |
| `projects.toml`, `local_projects.toml` | chemins absolus machine (ex. `G:\Projet\...`) |
| `whoami_cache.json`, `managed_config_cache.json`, `model_catalog_cache.json`, `utility_model_cache.json`, `experiment_*_cache.json`, `cache.toml` | caches régénérables |
| `config.toml.bak`, `vibehistory`, `storage_usage.stale`, `subscriptions/` | historique / backups / état éphémère |
| `plugin-data/`, `plugin-staging/`, `remote-plugins/` | packages/state des plugins (réinstallés automatiquement) |
| `hooks/cache/`, `hooks/vibe-token-optimization/` | re-téléchargeables via `hooks/sync-from-github.ps1` |

## Importer sur une machine (méthode script)

```powershell
# 1. cloner (repo privé : PAT GitHub, ex. env GITHUB_MCP_PAT ou credential helper)
git clone https://github.com/TheskellMalo/vibe-config.git C:\vibe-config
# 2. importer dans ~/.vibe (backup des fichiers existants en .pre-import.bak)
powershell -NoProfile -File C:\vibe-config\scripts\import-vibe-config.ps1 -CloneDir C:\vibe-config
# 3. lancer Vibe (ou /reload) — la config est en place
```

`import-vibe-config.ps1` copie vers `~/.vibe` : `config.toml`, `hooks.toml`, `hooks/` (top-level), `skills/`, `skills-registry-cache/store/`, `ui_startup_config.json`, `trusted_folders.toml`, en remplaçant les placeholders de chemin.

## Importer sans git (API + PAT)

Télécharger le zip du dépôt (`GET /repos/TheskellMalo/vibe-config/zipball` avec `Authorization: Bearer <PAT>`), extraire, puis copier les mêmes chemins dans `~/.vibe` à la main (remplacer `__USERPROFILE__` par `%USERPROFILE%`).

## Synchroniser une machine vers le dépôt

```powershell
cd C:\vibe-config
git pull
powershell -NoProfile -File scripts\sync-to-github.ps1   # copie ~/.vibe -> clone (templating), commit, push
```

## Règles

- `skills/` est la source de vérité ; ne pas rééditer à la main les 2 skills du registre en ligne (`candidature-automation`, `notion-conventions`) — ils viennent de `skills-registry-cache/store/`.
- Ne jamais committer `connector_bootstrap_cache.json` ni aucun fichier contenant des tokens.
- Rework des skills : suivre `PROCESSUS-CONVERSION.md` et `PROCESSUS-OPTIMISATION-TOKENS.md` (divulgation progressive, seuil ~8 Ko, garde-fous conservés dans le corps).
- Rollback : branche `backup/pre-code-mode-2026-12-08`.

## Linux / macOS

Meme depot, variantes -linux pour les fichiers dependants de l'OS :

```bash
# 1. cloner (repo prive : PAT GitHub, ex. env GITHUB_MCP_PAT ou gh auth login)
git clone https://github.com/TheskellMalo/vibe-config.git ~/vibe-config
# 2. importer dans ~/.vibe (backup *.pre-import.bak, chmod +x des .sh)
bash ~/vibe-config/scripts/import-vibe-config.sh ~/vibe-config
# 3. lancer Vibe (ou /reload)
```

Correspondances importees sous Linux : `AGENTS.md` -> `~/.vibe/AGENTS.md` ;
`config-linux.toml` -> `~/.vibe/config.toml` ; `hooks-linux.toml` -> `~/.vibe/hooks.toml` ;
`hooks/*` (dont `token-optimization.sh`, `patterns.txt`) -> `~/.vibe/hooks/` ;
`skills/` et `skills-registry-cache/store/` copies tels quels.

Synchroniser Linux vers le depot :

```bash
cd ~/vibe-config && git pull
bash scripts/sync-to-github.sh   # ~/.vibe -> clone (config -> config-linux.toml, hooks -> hooks-linux.toml), commit, push
```

L'acces reseau git du depot prive demande un PAT (variable d'environnement GITHUB_MCP_PAT
ou credential helper / `gh auth login`). Sans identifiants git, l'API GitHub reste utilisable
via le connecteur `connector_github_app` (lecture + push de fichiers).
