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
