---
name: claude-handoff-vibe
description: Hand the current conversation off to a fresh background agent that picks up the work immediately. - converti pour Vibe depuis mattpocock/skills @ 4cf254eb (in-progress).
---

> **Adaptation Vibe** : se charge à la demande (skill `claude-handoff-vibe`). Les références aux slash commands Claude Code, au Skill tool, aux hooks Claude, à `disable-model-invocation` sont sans équivalent Vibe : supprime-les ou adapte-les.

# Claude Handoff

Write a handoff summary of the current conversation so a fresh agent can continue the work. Save it to the temporary directory of the user's OS, then start a new session seeded with it as its prompt (dans Vibe : `start_session` avec le résumé comme premier message, `link: "attached"` si le travail fait partie de cette session, `"detached"` sinon). The new session starts in the current working directory and returns immediately; the user manages it from the session list.

Always give the new session a descriptive `title` (e.g. "Fix login bug"); it sets the name shown in the session list.

Include a "suggested skills" section in the summary, naming which skills the next agent should load.

Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information, since the summary becomes the agent's prompt.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the summary accordingly.
