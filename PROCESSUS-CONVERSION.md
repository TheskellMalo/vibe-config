# Processus de conversion des skills → Mistral Vibe

Dernière mise à jour : 2026-12-06. Ce document décrit le processus utilisé pour migrer
les skills « Claude » (archive `skills open source.zip`, 48 skills + plugins) vers le
harness Vibe, et sert de procédure pour **tout futur skill** (nouveau ou mise à jour).

## 1. Principes

- Un skill Vibe = dossier `<nom>/SKILL.md` + fichiers support, installé dans
  `~/.vibe/skills/` (global) ou `.vibe/skills/` (projet, dossier trusté).
- Frontmatter autorisé UNIQUEMENT : `name` (`^[a-z0-9-]+$`, = nom de dossier),
  `description` (1–1024 cars, texte de routing « load when… »), `user-invocable`,
  `allowed-tools`, `license`, `compatibility`, `metadata`. Toute autre clé est ignorée → supprimer.
- Divulgation progressive : la `description` est toujours en contexte ; le corps du
  SKILL.md se charge à l'activation ; les fichiers support (`references/`, `scripts/`…)
  se lisent à la demande via `read_file` (chemins relatifs au dossier du skill).
- Les skills du **registre en ligne** (ex. `candidature-automation`, `notion-conventions`,
  ajoutés à ce dépôt le 2026-12-06) sont copiés tels quels depuis le cache matérialisé
  `~/.vibe/skills-registry-cache/store/<id>/<n>/` — ne pas les rééditer à la main.

## 2. Pipeline (archive → Vibe)

1. **Recon** : inventorier l'archive, les skills déjà présents (built-in `vibe:*`,
   `browser:*`, `desktop:*`, `vibe-security:*` + skills user/projet + `skill_paths` dans
   `config.toml`). Supprimer les `skill_paths` morts.
2. **Analyse parallèle** (sous-agents `agents.spawn`, un par lot) : lire chaque skill
   en entier, lister ses dépendances externes avec citations, verdict par skill :
   - `INSTALL` — tel quel (frontmatter normalisé) ;
   - `ADAPT` — fonctionne dans Vibe après edits listés ;
   - `EXCLUDE` — entre en conflit avec Vibe (artefacts claude.ai, computer use,
     téléphonie, MCP local propriétaire absent, slash commands de plugin, doublon
     d'un built-in) ;
   - `SUPERSEDED` — couvert par un built-in Vibe (`skill-creator` → `vibe:skill-creator`).
3. **Adaptation** (sous-agents rédacteurs, dossiers disjoints) selon les règles :
   - « Claude Code / claude.ai artifacts » → Vibe / fichiers workspace + plugin `browser` ;
   - `Task`/subagents → `agents.spawn` ; `ask_user_input_v0` → `ask_user_question` ;
     `WebFetch` → `connector_web_search` ; `view`/`present_files` → `read_file`/chemin + browser ;
   - shell sh → PowerShell / git-bash ; chemins `/mnt/skills` → relatifs au dossier du skill ;
   - supprimer fichiers inertes (`.claude-plugin/`, `commands/`, `agents/*.yaml` Claude) ;
   - garder les garde-fous métier (consentement, jamais de paiement/appel/upload autonome,
     PHI, divulgation d'identité IA).
4. **Validation** : frontmatter (regex, clés autorisées, description 1–1024), 0 collision
   de noms, grep des résidus interdits (`claude.ai`, `Task tool`, `ask_user_input_v0`,
   `/mnt/skills`, `computer use`, `argument-hint`…), toutes les références internes résolues.
5. **Installation** : copier dans `~/.vibe/skills/<nom>/` (découverte par défaut, zéro config).
6. **Pack** : zip d'import pour le registre en ligne (Contexte → Skills → Importer) :
   un dossier par skill à la racine + `README.md` + `MANIFEST.md`.

## 3. Résultat de la migration du 2026-12-06

- 36 skills intégrés (19 INSTALL + 17 ADAPT), 12 exclus (conflits), puis 16 skills
  récupérés/adaptés en phase 2 (téléphonie → flux web-first + script d'appel ; computer use
  → `browser.open` sur le navigateur réel de l'utilisateur ; MCP viewer PDF reconstruit en
  `scripts/pdf_tools.py` + skills `/pdf-open|annotate|fill-form|sign` ; évals → `skill-evals`).
- Total : **53 skills** dans `~/.vibe/skills`, pack `Vibe-Skills-Pack-2026-12-06-v2.zip`.

## 4. Outils/skills utilisés PAR ce processus (à réutiliser)

- `vibe:vibe` (référence du harness : chemins, frontmatter, découverte, hooks, registre),
  `vibe:skill-creator` (schéma SKILL.md, scopes, validation).
- Sous-agents `agents.spawn` pour l'analyse/rédaction en parallèle (transcriptions hors contexte).
- `token-optimization` (règles de sobriété de contexte pendant la conversion).
- Connecteurs : `web_search`, `github_app` (ce dépôt), `google_drive`, `gmail`, `notion`.
- Outils : `bash` (PowerShell), `read_file`/`write_file`/`edit`, `run_typescript`
  (agrégations/mesures au lieu de lire les gros fichiers), `browser.open`.

## 5. Checklist pour un futur skill / une mise à jour

- [ ] Source identifiée (archive zip, registre en ligne, plugin, repo GitHub).
- [ ] Verdict : INSTALL / ADAPT / EXCLUDE / SUPERSEDED (justifié).
- [ ] Frontmatter conforme (name = dossier, description de routing ≤ 1024 cars).
- [ ] Dépendances Vibe remplacées (voir règles §2.3) ; garde-fous conservés.
- [ ] Validation : frontmatter + 0 collision + grep résidus + références résolues.
- [ ] Installé dans `~/.vibe/skills/` (ou copié depuis le cache registre si skill en ligne).
- [ ] Pack zip régénéré si diffusion en ligne ; ce dépôt mis à jour (`skills/<nom>/` +
      éventuellement `DEPLOIEMENT.md`).
- [ ] Optimisation tokens appliquée si le corps dépasse ~8 Ko (voir
      `PROCESSUS-OPTIMISATION-TOKENS.md`).
