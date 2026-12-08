---
name: internal-comms
description: A set of resources to help me write all kinds of internal communications, using the formats that my company likes to use. Use this skill whenever asked to write some sort of internal communications (status reports, leadership updates, 3P updates, company newsletters, FAQs, incident reports, project updates, etc.).
license: Complete terms in LICENSE.txt
---

> **Vibe note** — Tools available: `bash` (PowerShell, or git-bash for shell scripts), `read_file`/`write_file`/`edit`, `run_typescript`, `agents.spawn`, the `browser` plugin, and the connectors github, gmail, google_calendar, google_drive, notion, web_search. Support files live in this skill's directory (`examples/`), referenced with paths relative to it. There is no Slack connector in Vibe: gather context via the gmail / google_drive / google_calendar connectors, or ask the user to paste the relevant chat posts.

## Workflow

1. **Identify the communication type** from the request: 3P updates, company newsletter, FAQ answers, status reports, leadership updates, project updates, incident reports, or other.
2. **Load the matching guideline** from `examples/` and follow its formatting, tone, and content-gathering instructions:
   - `examples/3p-updates.md` — Progress/Plans/Problems team updates
   - `examples/company-newsletter.md` — company-wide newsletters
   - `examples/faq-answers.md` — FAQ responses
   - `examples/general-comms.md` — anything else (fallback)
3. If no guideline matches, ask for the desired format or more context via `ask_user_question`.

Keywords: 3P updates, company newsletter, company comms, weekly update, faqs, common questions, updates, internal comms.

## Style de travail (code mode)

- Gather context (gmail, google_drive, google_calendar, notion) in ONE `run_typescript` program (`Promise.allSettled`); aggregate in the sandbox and return only a compact summary to the conversation; intermediate notes go to the scratchpad — never paste raw dumps in chat.
