---
name: anthropics-skills-spec
description: Spécification du format Agent Skills (agentskills.io) et template de création de skills, adaptés depuis anthropics/skills @ c82f95bc (template/SKILL.md, spec/agent-skills-spec.md). Référence pour créer de nouvelles skills Vibe compatibles.
---

# Spécification Agent Skills + Template Vibe

Source : `anthropics/skills` @ `c82f95bc` — `template/SKILL.md`, `spec/agent-skills-spec.md`.

## Spec officielle

La spécification complète est publiée sur <https://agentskills.io/specification>.

## Template de skill (adapté pour Vibe)

```markdown
---
name: nom-de-la-skill
description: Description de ce que fait la skill et quand l'agent doit l'utiliser. Doit inclure les triggers (« Use when the user wants…, mentions…, asks for… ») pour favoriser l'auto-détection par le modèle.
---

# Instructions

Corps de la skill : marche à suivre, règles, exemples.
```

### Règles du frontmatter pour Vibe

- `name` : identifiant unique, suffixe `-vibe` pour les skills converties d'un repo externe.
- `description` : **c'est le mécanisme de déclenchement principal** en Vibe. Elle doit être « pushy » — inclure explicitement les contextes d'usage pour que le modèle auto-détecte la skill quand pertinent. Exemple : « Use when the user asks to build any new Studio system, or to automate a process… Planning only: no code is written until the user approves the plan. »
- Pas de `disable-model-invocation` en Vibe : toutes les skills sont model-invoked par défaut (auto-détection via description). Les skills « user-invoked » du modèle mattpocock sont simplement celles que l'utilisateur appelle par nom.

## Structure d'une skill

```
skills/<nom-skill>/
├── SKILL.md          # Frontmatter + instructions (obligatoire)
├── LICENSE.txt       # Licence du repo source (si conversion)
├── reference/        # Docs de référence (optionnel)
├── scripts/          # Scripts associés (optionnel, non exécutables dans le sandbox Vibe)
└── themes/           # Assets visuels (ex: theme-factory)
```

## Création vs mise à jour

- **Nouvelle skill** : partir du template ci-dessus, remplir la description avec des triggers explicites.
- **Mise à jour** : modifier le SKILL.md existant, la description peut évoluer pour ajouter/retirer des triggers.
