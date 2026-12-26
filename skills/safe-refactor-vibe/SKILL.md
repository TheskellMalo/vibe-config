---
name: safe-refactor-vibe
description: Restructure code while preserving behavior. Use for extraction, consolidation, ownership moves, or cleanup where verification must bracket structural edits. - converti pour Vibe depuis JuliusBrussee/caveman @ c5fea1e (Apache-2.0).
---

> **Adaptation Vibe** : se charge a la demande (skill `safe-refactor-vibe`). Les references aux slash commands, au proxy local et aux hooks du repo d'origine (JuliusBrussee/caveman) sont sans equivalent Vibe : ignorer ces sections.

# Safe refactor

Define behavior-preservation boundary and establish verification before structural edits.

- Keep feature changes outside refactor.
- Move one ownership boundary at a time.
- Preserve public interfaces, failure behavior, ordering, and compatibility unless explicitly scoped.
- Keep intermediate states buildable and testable.
- Avoid dependency or configuration growth without correctness need.

Run same proof after change. Stop when behavior matches and requested structure is achieved.
