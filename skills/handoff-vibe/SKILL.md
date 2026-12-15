---
name: handoff-vibe
description: Compact the current conversation into a handoff document for another agent to pick up - converti pour Vibe depuis mattpocock/skills @ 4cf254eb8ad1036500595515332f8b3030c25cce.
---

> **Adaptation Vibe** : se charge à la demande (skill `handoff-vibe`). Les références aux slash commands Claude Code, au Skill tool, aux hooks Claude, à `disable-model-invocation` sont sans équivalent Vibe : supprime-les ou adapte-les.

Write a handoff document summarising the current conversation so a fresh agent can continue the work. Save to the temporary directory of the user's OS (`$TMPDIR`, else `/tmp`; `%TEMP%` on Windows) - not the current workspace.

Start the document with the date and time you wrote it, and tell the next agent that every claim was true then but may have moved on: check any state (branches, PRs, issues) before acting on it.

Include a "suggested skills" section in the document, naming which skills (les skills `*-vibe` chargés à la demande via l'outil `skill`) the next agent should load.

Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user gave a focus when invoking this skill, treat it as a description of what the next session will focus on and tailor the doc accordingly.
