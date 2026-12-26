# vibe-config

Config portable de `~/.vibe` pour **Mistral Vibe** (CLI, Desktop, Web/ACP), déployable telle quelle sur **Windows (PowerShell 5.1 / WSL), Linux et macOS**, avec **profils de surface** (`desktop` / `cli` / `web`). Source unique de vérité : `manifest.toml`.

## Menu

- [À quoi sert ce dépôt](#à-quoi-sert-ce-dépôt)
- [Profils de surface](#profils-de-surface)
- [Arborescence](#arborescence)
  - [Skills](#skills)
  - [Subagents (agents/)](#subagents-agents)
  - [Knowledge](#knowledge)
  - [Instructions (AGENTS.md)](#instructions-agentsmd)
- [Installation rapide](#installation-rapide)
- [CI (GitHub Actions)](#ci-github-actions-workflow-ciyml)
- [Conventions](#conventions)
- [Sync bidirectionnel](#sync-bidirectionnel)
- [Vérification post-sync](#vérification-post-sync)

## À quoi sert ce dépôt

- Versionner et déployer la configuration Vibe : `config.toml`, `hooks-linux.toml` + `hooks/`, `skills/`, `knowledge/`, `agents/`, `AGENTS.md`, `trusted_folders.toml`.
- Garantir par la CI que la config reste **importable et valide** sur les deux OS.
- Tracer les adaptations de repos de skills externes (caveman, anthropics/skills…) dans la skill `harness-vibe-adaptation`.
- **Routage des modèles** : 8 subagents spécialisés, chacun avec le modèle optimal pour son type de tâche (benchmarks Artificial Analysis, déc. 2026).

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
├── config.toml              # variante Windows (templating __USERPROFILE*, 7 modèles + tarification AA)
├── config-linux.toml        # variante Linux/macOS (7 modèles + tarification AA)
├── hooks-linux.toml         # déclaration des hooks (variante Linux/macOS + Windows WSL)
├── hooks/                   # scripts des hooks (ConfigGuard, SkillActivation, SuperpowersActivation, GitGuardrails) + README
├── profiles/                # surcouches par profil de surface (desktop / cli / web)
│   └── desktop/             # hooks-windows-wsl.toml + ui_startup_config.json
├── scripts/                 # import / sync / verify (.ps1 PowerShell 5.1, .sh bash) + mock-llm.py (CI)
├── skills/                  # skills Vibe : candidature-automation, notion-conventions, model-router (maison) + conversions -vibe + harness-vibe-adaptation
├── agents/                  # 8 subagents Vibe avec routage par modèle (quick, coder, thinker, vision, budget, reviewer, audit, skills-scan)
├── knowledge/               # topics knowledge (préférences, specs, références, model-benchmarks)
├── trusted_folders.toml     # dossiers de confiance Vibe (trusted / untrusted)
├── AGENTS.md                # instructions permanentes (règle absolue silence, routage modèles, vérification post-sync, suivi repos)
└── .github/workflows/ci.yml # CI : 3 jobs (ubuntu, windows, vibe-cli)
```

### Skills

- **`candidature-automation`** (maison) : campagne d'emails de candidatures, tout métier — procédures numérotées, modèles validés par métier dans `metiers/<métier>/`, mémoire des entreprises connues.
- **`notion-conventions`** (maison) : 5 règles de style Notion obligatoires (red_bg, green_bg, layout deux-lignes, titres non numérotés, full-width).
- **`model-router`** (maison, ajout 2026-12-25) : routage automatique des demandes vers le subagent/modèle optimal selon le type de tâche, basé sur les benchmarks Artificial Analysis. Table de routage : quick→Nano, coder→DeepSeek, thinker→Flash, vision→Large 4, budget→GLM Flash, reviewer→DeepSeek max.
- **`harness-vibe-adaptation`** : pipeline de conversion de repos d'agents IA vers Vibe (v2.2) — modèle des 7 composants harness, conventions Vibe spécifiques, méthodologie de diagnostic, pipeline 5 phases avec 4 gates, routage, mapping. Références dans `reference/` (registre, handoff).
- **Conversions `*-vibe`** : skills adaptées depuis des repos externes (mattpocock/skills, obra/superpowers, anthropics/skills, JuliusBrussee/caveman…) ; suffixe `-vibe` + mention de la source/SHA.

### Subagents (agents/)

8 subagents délégables par le modèle, chacun avec le modèle optimal pour son type de tâche (benchmarks Artificial Analysis, déc. 2026 — détails dans `knowledge/model-benchmarks/`) :

| Subagent | Modèle | Thinking | Type de tâche |
|---|---|---|---|
| **`quick`** | mistral-5-0-nano | low | Questions simples, lectures, petites éditions (7.8 min/tâche, moins cher) |
| **`coder`** | deepseek-v4-1-flash-1017 | high | Code, tests, debug, refactoring (Coding Index ~49) |
| **`thinker`** | mistral-5-0-flash | max | Architecture, analyse complexe (Intelligence Index ~40) |
| **`vision`** | mistral-large-4-0 | high | Images, screenshots, documents visuels (seul multimodal natif) |
| **`budget`** | zai-glm-5-3-flash | low | Fort volume, budget serré (moins cher, ~$0.15/M) |
| **`reviewer`** | deepseek-v4-1-flash-1017 | max | Revue de code, audit sécurité (Coding Index max + raisonnement max) |
| **`audit`** | *(modèle session)* | *(défaut)* | Inventaire + audit sécurité d'un repo externe avant conversion (Phase 0/1 de `harness-vibe-adaptation`) |
| **`skills-scan`** | *(modèle session)* | *(défaut)* | Audit de composition des `skills/*/SKILL.md` (frontmatter, name/description, triggers, YAML) |

Limites : outils built-in uniquement (pas de MCP/connecteurs), retour texte seulement, héritent des hooks de la session. Le skill **`model-router`** guide le choix du subagent.

### Knowledge

| Topic | Contenu |
|---|---|
| `preferences/` | Habitudes de travail TheSkell : langue, Notion, livrables HTML, anti-complaisance, règles de modification des skills |
| `anthropics-skills-spec/` | Spécification Agent Skills (agentskills.io) + template de création de skills |
| `mattpocock-skills-model/` | Modèle d'invocation mattpocock (user-invoked vs model-invoked), glossaire, triage labels |
| `superpowers-references/` | Références et porting guide obra/superpowers |
| `model-benchmarks/` | Analyse comparative des 7 modèles Vibe (Intelligence Index, Coding Index, vitesse, prix AA déc. 2026) + tableau de routage |
| `context-economie/` | Méthode d'économie de contexte (bornes de lecture, délégation, compaction) |
| `recherche-documents-sensibles/` | Méthodes pour analyser des documents personnels/fiscaux sans fuite de données |
| `harness-vibe-adaptation/` | Registre des conversions de repos externes + handoff |
| `vibe-methode-optimisation/` | Méthode de réponse Vibe (concision, jalons, correctifs) |

### Instructions (AGENTS.md)

Instructions permanentes fusionnées :
- **Règle absolue** : zéro message intermédiaire entre appels d'outils (silence total jusqu'à la réponse finale)
- **Routage des modèles** : table de correspondance type de tâche → subagent/modèle optimal
- **Vérification post-sync** : 4 contrôles obligatoires après chaque push (pas de .bak, pas de CRLF, working tree propre, clone recalé)
- Style de réponse, réflexes méthode, optimisation des tokens, suivi des repos adaptés à Vibe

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

> **Note** : l'ancien workflow `auto-revert` a été **supprimé** (2026-12-26). Il causait des suppressions massives de fichiers (bug `fetch-depth: 1` → `git revert HEAD` traitait HEAD comme racine) et des boucles de revert. La CI seule suffit à détecter les problèmes.

## Conventions

- **Templating** : `__USERPROFILE__` / `__USERPROFILE_ESC__` / `__USERPROFILE_FWD__` remplacés à l'import ; aucun placeholder ne doit rester après import (`verify-import` échoue sinon).
- **Encodage** : UTF-8 **sans BOM**, pas de mojibake cp1252 (scanné en CI).
- **Fins de ligne** : `*.sh` en **LF** (obligatoire, `.gitattributes`), `*.ps1` : blob en **LF**, working tree en **CRLF** (`.gitattributes` : `text eol=crlf`). Ne pas pusher via API sans normaliser les `.ps1` en LF.
- **Fichiers `.bak`** : exclus par `.gitignore` (`*.bak`, `*.bak.*`). Ne jamais les committer.
- **Hooks** : fail open (exit 0 sans sortie en cas d'erreur) ; chemins sans guillemets autour d'espaces sur Windows natif (utiliser le symlink `/mnt/c/vibe-hooks` sous WSL, ou `$HOME` sous Linux).
- **Skills converties** : suffixe `-vibe` + mention de la source/SHA ; conversions tracées dans `skills/harness-vibe-adaptation/reference/registre-conversions.md`.
- **Jamais de secrets** dans ce dépôt (`.env`, clés, tokens exclus).

## Sync bidirectionnel

- `scripts/sync-to-github.ps1` / `sync-to-github.sh` : pousse la partie portable de `~/.vibe` vers ce dépôt.
- `scripts/verify-import.ps1` / `verify-import.sh` : `pre` (dépôt) / `post` (`~/.vibe` après import).

## Vérification post-sync

Après chaque `sync-to-github`, vérifier obligatoirement :

1. **Aucun `.bak` commité** : `git ls-tree -r origin/main --name-only | grep -i "\.bak"` doit être vide.
2. **Aucun CRLF dans les blobs** (hors `.ps1` working tree) : `git ls-files --eol | grep "i/crlf" | grep -v "\.ps1"` doit être vide.
3. **Working tree propre** : `git status --porcelain` ne doit rien montrer.
4. **Clone recalé sur le distant** : après un push via API, `git fetch origin && git reset --hard origin/main`.

Ces contrôles sont documentés dans `AGENTS.md` (section « Vérification post-sync »).
