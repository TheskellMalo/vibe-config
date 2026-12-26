---
name: surgical-patch-vibe
description: Fix bugs and small behavior changes at the narrowest responsible layer. Use when regression proof, preserved surrounding behavior, and task-relevant tests matter. - converti pour Vibe depuis JuliusBrussee/caveman @ c5fea1e (Apache-2.0).
---

> **Adaptation Vibe** : se charge a la demande (skill `surgical-patch-vibe`). Les references aux slash commands, au proxy local et aux hooks du repo d'origine (JuliusBrussee/caveman) sont sans equivalent Vibe : ignorer ces sections.

# Surgical patch

Reproduce failure first when economical; otherwise capture strongest available evidence.

- Trace symptom to responsible mechanism.
- Change narrowest layer that owns incorrect behavior.
- Preserve unrelated behavior and user changes.
- Avoid cleanup, renaming, and abstraction outside fix.
- Add only regression proof relevant to task.

Run focused proof plus nearest affected gate. Stop when failure is fixed and regression proof passes.
