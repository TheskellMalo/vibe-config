# vibe-config

Config portable de `~/.vibe` pour **Mistral Vibe** (CLI, Desktop, Web/ACP), déployable telle quelle sur **Windows (PowerShell 5.1 / WSL), Linux et macOS**, avec **profils de surface** (`desktop` / `cli` / `web`). Source unique de vérité : `manifest.toml`.

## Menu

- [À quoi sert ce dépôt](#à-quoi-sert-ce-dépôt)
- [Profils de surface](#profils-de-surface)
- [Arborescence](#arborescence)
  - [Skills](#skills)
  - [Knowledge](#knowledge)
  - [Instructions (AGENTS.md)](#instructions-agentsmd)
- [Installation rapide](#installation-rapide)
- [CI (GitHub Actions)](#ci-github-actions-workflow-ciyml)
- [Conventions](#conventions)
- [Sync bidirectionnel](#sync-bidirectionnel)

## À quoi sert ce dépôt

- Versionner et déployer la configuration Vibe : `config.toml`, `hooks-linux.toml` + `hooks/`, `skills/`, `knowledge/`, `AGENTS.md`, `trusted_folders.toml`.
- Garantir par la CI que la config reste **importable et valide** sur les deux OS ; **si la CI échoue, `main` est automatiquement remis au dernier commit sain** (auto-revert, voir `.github/workflows/ci.yml`).
- Tracer les adaptations de repos de skills externes (caveman, anthropics/skills…) dans la skill `harness-vibe-adaptation`.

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
├── hooks-linux.toml         # déclaration des hooks (variante Linux/macOS + Windows WSL)
├── hooks/                   # scripts des hooks (ConfigGuard, SkillActivation, SuperpowersActivation, GitGuardrails) + README
├── profiles/                # surcouches par profil de surface (desktop / cli / web)
│   └── desktop/             # hooks-windows-wsl.toml + ui_startup_config.json
├── scripts/                 # import / sync / verify (.ps1 PowerShell 5.1, .sh bash) + mock-llm.py (CI)
├── skills/                  # skills Vibe : candidature-automation, notion-conventions (maison) + conversions -vibe + harness-vibe-adaptation
├── agents/                  # subagents Vibe (audit repo externe, scan composition skills) — déployés dans ~/.vibe/agents/
├── knowledge/               # topics knowledge (préférences, specs, références)
├── trusted_folders.toml     # dossiers de confiance Vibe (trusted / untrusted)
├── AGENTS.md                # instructions permanentes (style de réponse, méthode, suivi repos)
└── .github/workflows/ci.yml # CI : 3 jobs + auto-revert
```

### Skills

- **`candidature-automation`** (maison) : campagne d'emails de candidatures, tout métier — procédures numérotées, modèles validés par métier dans `metiers/<métier>/`, mémoire des entreprises connues.
- **`notion-conventions`** (maison) : 5 règles de style Notion obligatoires (red_bg, green_bg, layout deux-lignes, titres non numérotés, full-width).
- **`harness-vibe-adaptation`** : pipeline de conversion de repos d'agents IA vers Vibe (v2.2) — modèle des 7 composants harness, conventions Vibe spécifiques, méthodologie de diagnostic, pipeline 5 phases avec 4 gates, routage, mapping. Références dans `reference/` (registre, handoff).
- **Conversions `*-vibe`** : skills adaptées depuis des repos externes (mattpocock/skills, obra/superpowers, anthropics/skills, JuliusBrussee/caveman…) ; suffixe `-vibe` + mention de la source/SHA.

### Subagents (agents/)

Subagents read-only délégables par le modèle (description = trigger, listée au démarrage de session) :

- **`audit`** : inventaire + audit sécurité d'un repo externe avant conversion (Phase 0/1 de `harness-vibe-adaptation`) — double lecture, scan anti-injection, licence, quarantaine. Outils : `read_file`, `grep`, `skill`.
- **`skills-scan`** : audit de composition des `skills/*/SKILL.md` (frontmatter, name/description, triggers, YAML, suffixe `-vibe`). Outils : `read_file`, `grep`.

Limites : outils built-in uniquement (pas de MCP/connecteurs), retour texte seulement, héritent des hooks de la session.

### Knowledge

| Topic | Contenu |
|---|---|
| `preferences/` | Habitudes de travail TheSkell : langue, Notion, livrables HTML, anti-complaisance, règles de modification des skills |
| `anthropics-skills-spec/` | Spécification Agent Skills (agentskills.io) + template de création de skills |
| `mattpocock-skills-model/` | Modèle d'invocation mattpocock (user-invoked vs model-invoked), glossaire, triage labels |
| `superpowers-references/` | Références et porting guide obra/superpowers |

### Instructions (AGENTS.md)

Instructions permanentes fusionnées : style de réponse (silence par défaut + progression par jalon), réflexes méthode (correctif immédiat, test précoce, chiffres vérifiés), optimisation des tokens, suivi des repos adaptés à Vibe.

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

Après import : lancer Vibe ou `/reload`. Les hooks actifs sont **ConfigGuard** (`pre_agent`, validation config), **SkillActivation** (`pre_agent`, activation skills sur déclencheurs), **SuperpowersActivation** (`pre_agent`, injection using-superpowers), et **GitGuardrails** (`pre_tool`, blocage commandes git dangereuses). Note : en `vibe -p` (headless), les hooks `pre_agent` ne tournent pas.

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
- **Skills converties** : suffixe `-vibe` + mention de la source/SHA ; conversions tracées dans `skills/harness-vibe-adaptation/reference/registre-conversions.md`.
- **Jamais de secrets** dans ce dépôt (`.env`, clés, tokens exclus).

## Sync bidirectionnel

- `scripts/sync-to-github.ps1` / `sync-to-github.sh` : pousse la partie portable de `~/.vibe` vers ce dépôt.
- `scripts/verify-import.ps1` / `verify-import.sh` : `pre` (dépôt) / `post` (`~/.vibe` après import).
