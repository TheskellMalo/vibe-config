# vibe-config

Dépôt privé de **TheSkell** = configuration **Mistral Vibe portable** (renommé depuis `skills` le 2026-12-08, car il contient désormais toute la config, pas seulement les skills).

Objectif : importer cette configuration sur n'importe quelle machine, la garder à jour depuis chaque machine, et pouvoir la réimporter à la demande.

## IA — procédure à suivre avant tout import (dans l'ordre)

> **Étape 0 — lire [`HANDOFF.md`](HANDOFF.md) avant toute action** : état canonique (SHA de référence), méthode de réflexion avant import (identifier l'OS, auditer la config en cours, décision versionnelle sans régression, import non destructif, vérification, hygiène anti-pollution), historique complet et leçons.

> Toute IA qui arrive sur ce dépôt (pour importer, synchroniser ou corriger) suit ces étapes. Piège historique du dépôt : un import Windows sous PowerShell 5.1 écrivait un BOM UTF-8 que `tomllib` rejette (`Invalid statement (at line 1, column 1)` → toute la config Vibe refusée au démarrage) et du mojibake cp1252 (`Ã©` au lieu de `é`, `â€"` au lieu de `—`, `Ã»` au lieu de `û`). Les scripts sont corrigés — ne réintroduis jamais `Set-Content -Encoding utf8` ni `Get-Content` sans `-Encoding UTF8` sous PS 5.1.

1. **Liste le dépôt** : racine (`AGENTS.md`, `config.toml`, `config-linux.toml`, `hooks.toml`, `hooks-linux.toml`, `ui_startup_config.json`, `trusted_folders.toml`, `README.md`, `IMPORT.md`, `DEPLOIEMENT.md`, `manifest.toml`)`IMPORT.md`, `DEPLOIEMENT.md`), `hooks/`, `scripts/`, `skills/` (55 skills), `skills-registry-cache/store/`.
2. **Détermine l'OS de la machine cible** : Windows (PowerShell) ou Linux/macOS (bash). En cas de doute : `uname` sous bash ; `$PSVersionTable` sous PowerShell.
3. **Choisis la configuration de cet OS — jamais celle de l'autre** :
   - Windows : `config.toml` + `hooks.toml`, import par `scripts/import-vibe-config.ps1` ;
   - Linux/macOS : `config-linux.toml` (installé comme `config.toml`) + `hooks-linux.toml` (installé comme `hooks.toml`), import par `scripts/import-vibe-config.sh`.
4. **Vérifie AVANT d'importer** (le dépôt doit être en UTF-8 **sans BOM**, placeholders `__USERPROFILE*` intacts dans `config.toml`/`hooks.toml` — ou `config-linux.toml`/`hooks-linux.toml`) :
   - Windows : `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-import.ps1 -Repo <dépôt> -Mode Pre`
   - Linux/macOS : `bash scripts/verify-import.sh pre <dépôt>`
   - Tout `FAIL` se corrige AVANT l'import (étape 7).
5. **Importe** : `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/import-vibe-config.ps1 -CloneDir <dépôt>` (Windows) ou `bash scripts/import-vibe-config.sh <dépôt>` (Linux/macOS). Backups automatiques `*.pre-import.bak` dans `~/.vibe`.
6. **Vérifie APRÈS l'import** (aucun BOM, aucun mojibake, aucun placeholder restant dans `~/.vibe`), puis **redémarre Vibe** :
   - Windows : `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-import.ps1 -Mode Post`
   - Linux/macOS : `bash scripts/verify-import.sh post`
   - Contrôle du démarrage dans `~/.vibe/logs/vibe.log` : aucun `Invalid statement`, aucun `Ignoring the trust store`. Le hook `Token Optimization` doit être actif.
   - Fichiers et drapeaux vérifiés pilotés par `manifest.toml` (racine du dépôt) : le mode `Post` le lit depuis le dépôt/clone hébergeant le script (paramètre `-Manifest` côté PowerShell pour un chemin explicite) ; le manifeste lui-même est contrôlé en mode `Pre`.7. **Fichier manquant ou non converti pour ton OS ?** Convertis-le toi-même, puis pousse-le dans le dépôt (il devient la source de vérité de cet OS) :
   - variante absente (ex. `config-linux.toml` manquant alors que tu es sous Linux) : dérive-la de l'autre variante — adapte les chemins de `__USERPROFILE*` vers `$HOME` (placeholder `__USERPROFILE_FWD__`), remplace le hook PowerShell par le hook bash (`token-optimization.sh`, cf. `hooks-linux.toml`) et retire les sections non portables (allowlists Windows, chemins `orca.exe`…) ;
   - BOM sur un fichier : réécris en UTF-8 sans BOM — `[IO.File]::WriteAllText($p, $txt, [Text.UTF8Encoding]::new($false))` en PowerShell, `sed -i '1s/^\xEF\xBB\xBF//'` en bash ;
   - mojibake (`Ã©`, `â€"`) : repars du fichier source du dépôt avec décodage UTF-8 explicite (`Get-Content -Raw -Encoding UTF8`), ne re-transforme jamais le fichier corrompu ;
   - placeholders restants dans `~/.vibe` : rejoue l'import du fichier avec le script patché.

## Règles d'encodage (critiques)

- Tous les fichiers texte du dépôt et de `~/.vibe` sont en **UTF-8 sans BOM** ; fins de ligne : LF pour `.md`/`.toml`/`.sh`/`.json`, CRLF pour `.ps1` (cf. `.gitattributes`).
- `tomllib` (Vibe) rejette tout BOM : `config.toml` → toute la config refusée (`Invalid statement at line 1, column 1`) ; `hooks.toml` → hooks sautés silencieusement ; `trusted_folders.toml` → « Ignoring the trust store » dans le log.
- PowerShell 5.1 : `Set-Content -Encoding utf8` écrit un BOM → toujours `[IO.File]::WriteAllText($p, $txt, [Text.UTF8Encoding]::new($false))` ; `Get-Content` sans `-Encoding UTF8` relit l'UTF-8 sans BOM comme du cp1252 → mojibake en cascade.
- Symptômes mojibake : `Ã©` pour `é`, `â€"` pour `—`/`–`/`’`, `Ã»` pour `û`.
- Vérification systématique : `scripts/verify-import.ps1` / `scripts/verify-import.sh` (modes `Pre`/`Post`, code retour 0 = OK, 1 = échec).
- La CI (`.github/workflows/ci.yml`) rejette tout push qui réintroduit un BOM, du mojibake ou un TOML invalide (manifeste + TOML racine), sur les deux OS.- `ui_startup_config.json` est un cache UI régénéré par l'app : exempté du contrôle mojibake (descriptions possiblement encodées bizarrement, sans impact).

## Contenu

| Chemin | Rôle |
|---|---|
| `skills/` | **55 skills** (53 du pack + 2 du registre en ligne), version v3 « code mode » (rework 2026-12-08 : divulgation progressive + sections « Style de travail (code mode) ») — **source de vérité** |
| `config.toml` | configuration Vibe **Windows** (modèles, connecteurs, préférences) — chemins templatés `__USERPROFILE*` |
| `config-linux.toml` | configuration Vibe **Linux/macOS** (installée comme `config.toml` par `import-vibe-config.sh`) |
| `hooks.toml` + `hooks/` | hooks utilisateur Windows (ex. Token Optimization) — chemins templatés |
| `hooks-linux.toml` | hooks utilisateur Linux/macOS (installée comme `hooks.toml`) |
| `skills-registry-cache/store/` | cache des skills du registre en ligne (importés tels quels, ne pas rééditer à la main) |
| `ui_startup_config.json` | préférences UI (thème, modèle actif, agents…) — cache régénéré par l'app |
| `trusted_folders.toml` | dossiers de confiance |
| `Vibe-Skills-Pack-2026-12-06.zip` | archive d'origine des 53 skills (v1, non reworkée) |
| `DEPLOIEMENT.md`, `PROCESSUS-CONVERSION.md`, `PROCESSUS-OPTIMISATION-TOKENS.md` | processus (déploiement, conversion, optimisation tokens) |
| `IMPORT.md` | **guide d'import / sync entre machines** |
| `scripts/import-vibe-config.ps1` | importe ce dépôt dans `~/.vibe` sur la machine courante (Windows) |
| `scripts/import-vibe-config.sh` | idem Linux/macOS |
| `scripts/sync-to-github.ps1` / `scripts/sync-to-github.sh` | poussent la config portable de `~/.vibe` vers ce dépôt |
| `scripts/verify-import.ps1` / `scripts/verify-import.sh` | vérifient l'encodage (BOM, UTF-8, placeholders, mojibake) avant et après import |
| `manifest.toml` | **source unique de vérité des fichiers gérés** (mappings OS, drapeaux verify, répertoires binaires) — lu par les 6 scripts, aucun fallback |
| `.github/workflows/ci.yml` | CI GitHub Actions (push/PR) : tomllib (manifeste + TOML racine), verify-import Pre sur les 2 OS, ShellCheck, PSScriptAnalyzer, scans BOM/mojibake |
> Les chemins absolus de la machine d'origine sont remplacés par des placeholders
> (`__USERPROFILE__`, `__USERPROFILE_ESC__`, `__USERPROFILE_FWD__`) ; ils sont réinjectés
> au moment de l'import (voir `IMPORT.md`).

## Utilisation rapide

- **Importer sur une machine** : `git clone https://github.com/TheskellMalo/vibe-config.git` puis suivre la **procédure IA** ci-dessus (choix OS → `verify-import` Pre → import → `verify-import` Post → redémarrage). Voir `IMPORT.md` pour le détail, y compris sans git.
- **Synchroniser après des modifs locales** : `powershell -File scripts/sync-to-github.ps1` depuis le clone (nécessite git + PAT).
- **Rollback skills** : branche `backup/pre-code-mode-2026-12-08` (état avant le rework code mode).

## Multi-OS : Windows & Linux/macOS

Le depot est deployable sur les deux OS. Chaque artefact Windows a son pendant Linux :

| Artefact | Windows | Linux/macOS |
|---|---|---|
| Méthode de réponse (AGENTS.md) | `%USERPROFILE%\.vibe\AGENTS.md` via `scripts/import-vibe-config.ps1` | `~/.vibe/AGENTS.md` via `scripts/import-vibe-config.sh` |
| Configuration | `config.toml` (chemins `__USERPROFILE*` Windows) | `config-linux.toml` (chemins `__USERPROFILE_FWD__` = `$HOME`) |
| Hooks | `hooks.toml` (hook PowerShell) | `hooks-linux.toml` (hook bash, installe comme `hooks.toml`) |
| Scripts import/sync | `scripts/import-vibe-config.ps1`, `scripts/sync-to-github.ps1` | `scripts/import-vibe-config.sh`, `scripts/sync-to-github.sh` |
| Hook Token Optimization | `hooks/token-optimization.ps1` + `hooks/patterns.txt` | `hooks/token-optimization.sh` + `hooks/patterns.txt` |

Regles de templating communes : les chemins personnels sont stockes en placeholders
(`__USERPROFILE__`, `__USERPROFILE_ESC__`, `__USERPROFILE_FWD__`) ; sous Linux/macOS les trois
sont remplaces par `$HOME` a l'import, et `sync-to-github.sh` re-templatisse `$HOME` en
`__USERPROFILE_FWD__`. Les scripts importent/synchronisent aussi `AGENTS.md` (méthode de
réponse : traiter la demande en entier puis répondre une fois, exception action utilisateur).
