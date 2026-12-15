---
name: implement-vibe
description: "Implement a piece of work based on a spec or set of tickets - converti pour Vibe depuis mattpocock/skills @ 4cf254eb8ad1036500595515332f8b3030c25cce"
---

> **Adaptation Vibe** : se charge à la demande (skill `implement-vibe`). Les références aux slash commands Claude Code, au Skill tool, aux hooks Claude, à `disable-model-invocation` sont sans équivalent Vibe : supprime-les ou adapte-les.

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it (and its spec, if any) from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

Charge le skill `tdd-vibe` where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, commit your work to the current branch.

Then charge le skill `code-review-vibe` to review all commits made in this session. Commit any fixes on top.
