# vibe-config

Dépôt privé de **TheSkell** = configuration **Mistral Vibe portable** (renommé depuis `skills` le 2026-12-08, car il contient désormais toute la config, pas seulement les skills).

Objectif : importer cette configuration sur n'importe quelle machine, la garder à jour depuis chaque machine, et pouvoir la réimporter à la demande.

## Contenu

| Chemin | Rôle |
|---|---|
| `skills/` | **55 skills** (53 du pack + 2 du registre en ligne), version v3 « code mode » (rework 2026-12-08 : divulgation progressive + sections « Style de travail (code mode) ») — **source de vérité** |
| `config.toml` | configuration Vibe (modèles, connecteurs, préférences) — chemins utilisateur templatés |
| `hooks.toml` + `hooks/` | hooks utilisateur (ex. Token Optimization) — chemins templatés |
| `skills-registry-cache/store/` | cache des skills du registre en ligne (importés tels quels, ne pas rééditer à la main) |
| `ui_startup_config.json` | préférences UI (thème, modèle actif, agents…) |
| `trusted_folders.toml` | dossiers de confiance |
| `Vibe-Skills-Pack-2026-12-06.zip` | archive d'origine des 53 skills (v1, non reworkée) |
| `DEPLOIEMENT.md`, `PROCESSUS-CONVERSION.md`, `PROCESSUS-OPTIMISATION-TOKENS.md` | processus (déploiement, conversion, optimisation tokens) |
| `IMPORT.md` | **guide d'import / sync entre machines** |
| `scripts/import-vibe-config.ps1` | importe ce dépôt dans `~/.vibe` sur la machine courante |
| `scripts/sync-to-github.ps1` | pousse la config portable de `~/.vibe` vers ce dépôt |

> Les chemins absolus de la machine d'origine sont remplacés par des placeholders
> (`__USERPROFILE__`, `__USERPROFILE_ESC__`, `__USERPROFILE_FWD__`) ; ils sont réinjectés
> au moment de l'import (voir `IMPORT.md`).

## Utilisation rapide

- **Importer sur une machine** : `git clone https://github.com/TheskellMalo/vibe-config.git` puis
  `powershell -File scripts/import-vibe-config.ps1` (voir `IMPORT.md` pour le détail, y compris sans git).
- **Synchroniser après des modifs locales** : `powershell -File scripts/sync-to-github.ps1` depuis le clone.
- **Rollback skills** : branche `backup/pre-code-mode-2026-12-08` (état avant le rework code mode).

## Multi-OS : Windows & Linux/macOS

Le depot est deployable sur les deux OS. Chaque artefact Windows a son pendant Linux :

| Artefact | Windows | Linux/macOS |
|---|---|---|
| Méthode de réponse (AGENTS.md) | `%USERPROFILE%\.vibe\AGENTS.md` via `scripts/import-vibe-config.ps1` | `~/.vibe/AGENTS.md` via `scripts/import-vibe-config.sh` |
| Configuration | `config.toml` (chemins `__USERPROFILE__*` Windows) | `config-linux.toml` (chemins `__USERPROFILE_FWD__` = `$HOME`) |
| Hooks | `hooks.toml` (hook PowerShell) | `hooks-linux.toml` (hook bash, installe comme `hooks.toml`) |
| Scripts import/sync | `scripts/import-vibe-config.ps1`, `scripts/sync-to-github.ps1` | `scripts/import-vibe-config.sh`, `scripts/sync-to-github.sh` |
| Hook Token Optimization | `hooks/token-optimization.ps1`, `hooks/sync-from-github.ps1` | `hooks/token-optimization.sh`, `hooks/sync-from-github.sh` |

Regles de templating communes : les chemins personnels sont stockes en placeholders
(`__USERPROFILE__`, `__USERPROFILE_ESC__`, `__USERPROFILE_FWD__`) ; sous Linux/macOS les trois
sont remplaces par `$HOME` a l'import, et `sync-to-github.sh` re-templatisse `$HOME` en
`__USERPROFILE_FWD__`. Les scripts importent/synchronisent aussi `AGENTS.md` (méthode de
réponse : traiter la demande en entier puis répondre une fois, exception action utilisateur).
