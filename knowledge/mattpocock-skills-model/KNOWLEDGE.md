---
name: mattpocock-skills-model
description: Modèle d'invocation et organisation des skills mattpocock/skills adaptés à Vibe — quelles skills sont auto-détectées (model-invoked) vs appelées explicitement (user-invoked), vocabulaire du domaine, et règles de documentation. Adapté depuis mattpocock/skills @ 4cf254eb (.agents/invocation.md, AGENTS.md, GLOSSARY.md, SCOPE.md).
---

# Modèle d'invocation mattpocock/skills → Vibe

Source : `mattpocock/skills` @ `4cf254eb` — `.agents/invocation.md`, `AGENTS.md`, `GLOSSARY.md`, `SCOPE.md`, `docs/agents/triage-labels.md`.

## Invocation : model-invoked vs user-invoked

Dans le repo original (Claude Code), chaque skill est classée selon un axe unique : **qui peut la déclencher**.

| Type | Comportement original (Claude) | Équivalent Vibe |
|---|---|---|
| **Model-invoked** | Le modèle peut l'invoquer automatiquement (`disable-model-invocation` absent). La `description` est riche en triggers (« Use when the user wants… mentions… asks for… ») pour favoriser l'auto-détection. | Skill `*-vibe` avec une `description` détaillée contenant les triggers. Vibe auto-détecte via la description. |
| **User-invoked** | Seul l'humain peut la déclencher (`disable-model-invocation: true`). La `description` est un résumé humain. | Skill `*-vibe` que l'utilisateur appelle explicitement par son nom. La description reste concise. |

**Règle de test** : une skill reste model-invoked si le modèle peut utilement la solliciter de lui-même. La réutilisation est la raison d'extraire une skill, pas le test.

### Liste des skills user-invoked (à appeler explicitement, l'agent ne les auto-détecte pas)

D'après le repo source, les skills suivantes sont user-invoked :
- `ask-matt-vibe` — routeur vers les skills (l'humain choisit)
- `to-spec-vibe` — transforme la conversation en spec
- `to-tickets-vibe` — découpe un plan en tickets
- `triage-vibe` — travaille les issues entrantes
- `grill-me-vibe` — session de grilling interactive
- `handoff-vibe` — passation à un autre agent
- `claude-handoff-vibe` — idem (in-progress)
- `teach-vibe` — enseigne un concept
- `wait-what-vibe` — re-pitch un message qui n'a pas atterri
- `to-questionnaire-vibe` — transforme une décision en questionnaire
- `wizard-vibe` — génère un wizard bash interactif

### Liste des skills model-invoked (auto-détectées par description)

Toutes les autres skills `*-vibe` de mattpocock (engineering + productivity) : `code-review-vibe`, `tdd-vibe`, `implement-vibe`, `implement-spec-vibe`, `research-vibe`, `retro-vibe`, `pr-vibe`, `grilling-vibe`, `grill-with-docs-vibe`, `diagnosing-bugs-vibe`, `domain-modeling-vibe`, `codebase-design-vibe`, `improve-codebase-architecture-vibe`, `prototype-vibe`, `wayfinder-vibe`, `setup-matt-pocock-skills-vibe`, `migrate-to-shoehorn-vibe`, `scaffold-exercises-vibe`, `git-guardrails-vibe`, `setup-ts-deep-modules-vibe`, `writing-for-agents-vibe`, `writing-fragments-vibe`, `writing-shape-vibe`, `writing-beats-vibe`, `perfect-docs-vibe`, `software-factory-vibe`, `ea-vibe`, `loop-me-vibe`.

## Dépendances entre skills

Dans le repo original, les dépendances sont exprimées par « Call the Skill tool with <nom> » — un appel explicite, pas une référence croisée de fichier. En Vibe : une skill qui doit en appeler une autre dit explicitement « charge la skill `xxx-vibe` avec l'outil `skill` ».

## Organisation en buckets

| Bucket original | Contenu | Équivalent Vibe |
|---|---|---|
| `engineering/` | Skills de code quotidiennes | Skills `*-vibe` engineering dans `skills/` |
| `productivity/` | Workflows non-code | Skills `*-vibe` productivity dans `skills/` |
| `misc/` | Peu utilisées, gelées | `git-guardrails-vibe`, `migrate-to-shoehorn-vibe`, `scaffold-exercises-vibe` |
| `in-progress/` | Beta publiques | `claude-handoff-vibe`, `ea-vibe`, `loop-me-vibe`, `perfect-docs-vibe`, `setup-ts-deep-modules-vibe`, `software-factory-vibe`, `writing-beats-vibe`, `writing-fragments-vibe`, `writing-shape-vibe` |
| `deprecated/` | Plus utilisées | Non converties |

## Vocabulaire du domaine (GLOSSARY.md adapté)

- **Issue tracker** : l'outil qui héberge les issues d'un repo (GitHub Issues, Linear, ou fichiers markdown locaux `.scratch/`). Évite : « backlog manager », « backlog backend ».
- **Issue** : une unité de travail suivie dans l'issue tracker (bug, tâche, spec, slice). Évite : « ticket » (sauf pour citer un système externe ou un « decision ticket »).
- **Decision ticket** : un `wayfinder` unit — une issue enfant d'un `wayfinder:map` portant une question dont la résolution est une décision.
- **Triage role** : label canonique d'une state machine appliqué à une issue pendant le triage (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`).

## Triage labels (docs/agents/triage-labels.md adapté)

| Rôle canonique | Label GitHub | Signification |
|---|---|---|
| `needs-triage` | `needs-triage` | Le mainteneur doit évaluer cette issue |
| `needs-info` | `needs-info` | En attente d'infos du rapporteur |
| `ready-for-agent` | `ready-for-agent` | Spécifié, prêt pour un agent autonome |
| `ready-for-human` | `ready-for-human` | Nécessite une implémentation humaine |
| `wontfix` | `wontfix` | Ne sera pas traité |

## Scope (SCOPE.md adapté)

Ce repo est un ensemble de skills personnelles, délibérément petit. Toute nouvelle skill proposée doit décrire une **vraie failure observée** (pas une amélioration hypothétique) ET respecter la philosophie du repo (pas une option de config, pas une branche spécifique à un harness). Les skills proposées qui se composent de skills existantes n'obtiennent pas de nouvelle skill.

## Writing docs (.agents/writing-docs.md adapté)

Chaque skill promue (engineering/productivity) a une page de doc humaine structurée en 4 sections : **What it does**, **When to reach for it**, **Common questions**, **It's working if**. En Vibe, ces informations sont intégrées directement dans la `description` de la skill ou dans son SKILL.md, car Vibe n'a pas de site de docs externe.
