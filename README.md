# vibe-config

Config portable de `~/.vibe` pour **Mistral Vibe** (CLI, Desktop, ACP), déployable telle quelle sur **Windows (PowerShell 5.1 / WSL), Linux et macOS**. Source unique de vérité : `manifest.toml`.

## À quoi sert ce dépôt

- Versionner et déployer la configuration Vibe : `config.toml`, `hooks.toml` + `hooks/`, `skills/`, `knowledge/`, `AGENTS.md`.
- Garantir par la CI que la config reste **importable et valide** sur les deux OS (voir `.github/workflows/ci.yml`).
- Tracer les adaptations de repos de skills externes (caveman, anthropics/skills…) dans `knowledge/harness-vibe-adaptation/`.

## Arborescence

```
vibe-config/
├── manifest.toml            # source unique de vérité (fichiers gérés, variantes win/linux, [[dir]] binaires)
├── config.toml              # variante Windows (templating __USERPROFILE*)
├── config-linux.toml        # variante Linux/macOS
├── hooks.toml               # variante Windows native (sans WSL)
├── hooks-windows-wsl.toml   # variante Windows+WSL (active sur ce poste)
├── hooks-linux.toml         # variante Linux/macOS
├── hooks/                   # scripts des hooks (ConfigGuard, SkillActivation) + README
├── scripts/                 # import / sync / verify (.ps1 PowerShell 5.1, .sh bash) + mock-llm.py (CI)
├── skills/                  # skills Vibe (les converties portent le suffixe -vibe)
├── skills-registry-cache/   # cache du registre de skills (binaire)
├── knowledge/               # knowledge (méthode d'adaptation harness → Vibe + registre)
├── AGENTS.md                # instructions permanentes (style de réponse)
└── .github/workflows/ci.yml # CI : 3 jobs (voir ci-dessous)
```

## Installation rapide

```powershell
# Windows (PowerShell 5.1)
Clone-Repo puis : powershell -NoProfile -ExecutionPolicy Bypass -File scripts\import-vibe-config.ps1 -CloneDir .
```

```bash
# Linux / macOS (Fedora, Debian, …)
git clone <ce dépôt> && cd vibe-config
bash scripts/import-vibe-config.sh .            # importe dans ~/.vibe
bash scripts/verify-import.sh both .             # vérifie le dépôt + ~/.vibe après import
```

Après import : lancer Vibe ou `/reload`. Les hooks `pre_agent` actifs sont **ConfigGuard** (validation de la config) et **SkillActivation** (active les skills `*-vibe` sur déclencheurs dans le prompt, ex. « caveman mode »). Note : en `vibe -p` (headless), les hooks `pre_agent` ne tournent pas.

## CI (GitHub Actions, workflow `ci.yml`)

| Job | Runner | Rôle |
|---|---|---|
| `ubuntu` | ubuntu-latest | TOML/manifest stricts, `verify-import.sh pre`, ShellCheck `scripts/*.sh hooks/*.sh`, `py_compile hooks/tools/*.py`, scan BOM/mojibake, PSScriptAnalyzer (PS 5.1) |
| `windows` | windows-latest (PowerShell 5.1) | `verify-import.ps1` pre + **import réel end-to-end** + verify post |
| `vibe-cli` | ubuntu-latest | installe le **vrai Vibe CLI**, importe la config dans un faux HOME, lance `vibe -p` contre un **mock LLM local** (`scripts/mock-llm.py`, SSE, aucune clé API), et smoke-teste le hook `SkillActivation` avec un vrai payload `pre_agent` |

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
