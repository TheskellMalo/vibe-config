# vibe-config

Config portable de `~/.vibe` pour **Mistral Vibe** (CLI, Desktop, Web/ACP), déployable telle quelle sur **Windows (PowerShell 5.1 / WSL), Linux et macOS**, avec **profils de surface** (`desktop` / `cli` / `web`). Source unique de vérité : `manifest.toml`.

## À quoi sert ce dépôt

- Versionner et déployer la configuration Vibe : `config.toml`, `hooks.toml` + `hooks/`, `skills/`, `knowledge/`, `AGENTS.md`, `trusted_folders.toml`.
- Garantir par la CI que la config reste **importable et valide** sur les deux OS ; **si la CI échoue, `main` est automatiquement remis au dernier commit sain** (auto-revert, voir `.github/workflows/ci.yml`).
- Tracer les adaptations de repos de skills externes (caveman, anthropics/skills…) dans `knowledge/harness-vibe-adaptation/`.

## Profils de surface

La **racine du dépôt est le profil `web`** : elle est lue telle quelle par la synchro de compte côté serveur Mistral et n'est jamais importée en local. Chaque poste local choisit son profil à l'import.

| Profil | Surcouche dans `profiles/<profil>/` |
|---|---|
| `web` | *(aucune : la racine du dépôt est le profil web)* |
| `desktop` | `ui_startup_config.json` (cache UI de l'app Desktop) + `hooks-windows-wsl.toml` (variante WSL de `hooks.toml`, choisie à l'import si `wsl.exe` est présent) |
| `cli` | *(aucune surcouche : config racine)* |

Sélection : `import-vibe-config.ps1 -Profile desktop` (défaut), ou `VIBE_PROFILE=desktop` ; le choix est **persisté dans `~/.vibe/.vibe-profile`**. Chaque entrée du manifest porte un champ `profile` (`all` par défaut) qui détermine les surfaces où elle est importée ; `web` n'est jamais importé en local.

## Arborescence

```
vibe-config/
├── manifest.toml            # source unique de vérité (fichiers gérés, variantes win/linux, profils de surface)
├── config.toml              # variante Windows (templating __USERPROFILE*)
├── config-linux.toml        # variante Linux/macOS
├── hooks.toml               # variante Windows native (sans WSL)
├── hooks-linux.toml          # variante Linux/macOS
├── hooks/                   # scripts des hooks (ConfigGuard, SkillActivation) + README
├── profiles/                # surcouches par profil de surface (desktop / cli / web)
│   └── desktop/             # hooks-windows-wsl.toml + ui_startup_config.json
├── scripts/                 # import / sync / verify (.ps1 PowerShell 5.1, .sh bash) + mock-llm.py (CI)
├── skills/                  # skills Vibe : candidature-automation (maison) + conversions -vibe
├── skills-registry-cache/   # cache du registre de skills (binaire)
├── knowledge/               # topics knowledge (détail ci-dessous)
├── trusted_folders.toml     # dossiers de confiance Vibe (trusted / untrusted)
├── AGENTS.md                # instructions permanentes (style de réponse)
└── .github/workflows/ci.yml # CI : 3 jobs + auto-revert
```

### Skills

- **`candidature-automation`** (maison) : campagne d'emails de candidatures, tout métier — procédures numérotées (liste, suivi Google Sheets avec `update_file` prioritaire, point post-campagne), modèles validés par métier dans `metiers/<métier>/`, mémoire des entreprises connues et **pièges techniques Vibe** (limite 16 Mo, cache de rejeu, progression par jalon).
- **Conversions `*-vibe`** : skills adaptées depuis des repos externes (mattpocock/skills, obra/superpowers, anthropics/skills…) ; suffixe `-vibe` + mention de la source/SHA, conversions tracées dans `knowledge/harness-vibe-adaptation/registre-conversions.md`.

### Knowledge

| Topic | Contenu |
|---|---|
| `harness-vibe-adaptation/` | Méthode d'adaptation des repos d'agents IA vers Vibe (routage fork/branche/recréation, leçons frontmatter YAML + mojibake PS 5.1) + registre des conversions |
| `preferences/` | Habitudes de travail TheSkell : langue, Notion, livrables HTML, anti-complaisance, règles de modification des skills |
| `vibe-methode-optimisation/` | Méthode de réponse Vibe, issue de l'analyse des conversations du 15-17/12/2026 : réponse directe en premier, progression par jalon, correctif immédiat après incident, chiffres vérifiés, test précoce des outils |

## Installation rapide

```powershell
# Windows (PowerShell 5.1)
Clone-Repo puis : powershell -NoProfile -ExecutionPolicy Bypass -File scripts\import-vibe-config.ps1 -CloneDir . [-Profile desktop]
```

```bash
# Linux / macOS (Fedora, Debian, …)
git clone <ce dépôt> && cd vibe-config
bash scripts/import-vibe-config.sh .            # importe dans ~/.vibe (profil via VIBE_PROFILE)
bash scripts/verify-import.sh both .             # vérifie le dépôt + ~/.vibe après import
```

Après import : lancer Vibe ou `/reload`. Les hooks `pre_agent` actifs sont **ConfigGuard** (validation de la config) et **SkillActivation** (active les skills `*-vibe` sur déclencheurs dans le prompt, ex. « caveman mode »). Note : en `vibe -p` (headless), les hooks `pre_agent` ne tournent pas.

## CI (GitHub Actions, workflow `ci.yml`)

| Job | Runner | Rôle |
|---|---|---|
| `ubuntu` | ubuntu-latest | TOML/manifest stricts, `verify-import.sh pre`, ShellCheck `scripts/*.sh hooks/*.sh`, `py_compile hooks/tools/*.py`, scan BOM/mojibake, PSScriptAnalyzer (PS 5.1) |
| `windows` | windows-latest (PowerShell 5.1) | `verify-import.ps1` pre + **import réel end-to-end** + verify post |
| `vibe-cli` | ubuntu-latest | installe le **vrai Vibe CLI**, importe la config dans un faux HOME, lance `vibe -p` contre un **mock LLM local** (`scripts/mock-llm.py`, SSE, aucune clé API), et smoke-teste le hook `SkillActivation` avec un vrai payload `pre_agent` |

Si un job échoue, un **auto-revert** remet `main` au dernier commit sain : le dépôt reste toujours importable.

## Conventions

- **Templating** : `__USERPROFILE__` / `__USERPROFILE_ESC__` / `__USERPROFILE_FWD__` remplacés à l'import ; aucun placeholder ne doit rester après import (`verify-import` échoue sinon).
- **Encodage** : UTF-8 **sans BOM**, pas de mojibake cp1252 (scanné en CI).
- **Fins de ligne** : `*.sh` en **LF** (obligatoire, `.gitattributes`), `*.ps1` en CRLF.
- **Hooks** : fail open (exit 0 sans sortie en cas d'erreur) ; chemins sans guillemets autour d'espaces sur Windows natif (utiliser le symlink `/mnt/c/vibe-hooks` sous WSL, ou `$HOME` sous Linux).
- **Skills converties** : suffixe `-vibe` + mention de la source/SHA ; conversions tracées dans `knowledge/harness-vibe-adaptation/registre-conversions.md`.
- **Jamais de secrets** dans ce dépôt (`.env`, clés, tokens exclus).

## Sync bidirectionnel

- `scripts/sync-to-github.ps1` / `sync-to-github.sh` : pousse la partie portable de `~/.vibe` vers ce dépôt.
- `scripts/verify-import.ps1` / `verify-import.sh` : `pre` (dépôt) / `post` (`~/.vibe` après import).
