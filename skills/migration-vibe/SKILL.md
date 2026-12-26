---
name: migration-vibe
description: Implement reversible compatibility-safe transitions. Use for schema, data, API, protocol, configuration, or dependency migrations requiring rollback and preservation proof. - converti pour Vibe depuis JuliusBrussee/caveman @ c5fea1e (Apache-2.0).
---

> **Adaptation Vibe** : se charge a la demande (skill `migration-vibe`). Les references aux slash commands, au proxy local et aux hooks du repo d'origine (JuliusBrussee/caveman) sont sans equivalent Vibe : ignorer ces sections.

# Migration

Map current readers, writers, data shape, compatibility window, and ownership before editing.

- Define forward path and rollback path.
- Preserve existing data; make destructive steps explicit and separately authorized.
- Keep mixed-version operation safe where rollout can overlap.
- Sequence expand, migrate, verify, then contract when applicable.
- Make retries idempotent and partial failure observable.
- Verify old and new paths at required transition stages.

Stop after requested stage passes; do not perform later destructive contraction implicitly.
