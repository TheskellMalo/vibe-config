---
name: internal-comms
description: A set of resources to help me write all kinds of internal communications, using the formats that my company likes to use. Use this skill whenever asked to write some sort of internal communications (status reports, leadership updates, 3P updates, company newsletters, FAQs, incident reports, project updates, etc.).
license: Complete terms in LICENSE.txt
---

> **Vibe note** — Tools available: `bash` (PowerShell, or git-bash for shell scripts), `read_file`/`write_file`/`edit`, `run_typescript`, `agents.spawn`, the `browser` plugin, and the connectors github, gmail, google_calendar, google_drive, notion, web_search. Support files live in this skill's directory (`examples/`), referenced with paths relative to it. There is no Slack connector in Vibe: gather context via the gmail / google_drive / google_calendar connectors, or ask the user to paste the relevant chat posts.

## When to use this skill
To write internal communications, use this skill for:
- 3P updates (Progress, Plans, Problems)
- Company newsletters
- FAQ responses
- Status reports
- Leadership updates
- Project updates
- Incident reports

## How to use this skill

To write any internal communication:

1. **Identify the communication type** from the request
2. **Load the appropriate guideline file** from the `examples/` directory:
    - `examples/3p-updates.md` - For Progress/Plans/Problems team updates
    - `examples/company-newsletter.md` - For company-wide newsletters
    - `examples/faq-answers.md` - For answering frequently asked questions
    - `examples/general-comms.md` - For anything else that doesn't explicitly match one of the above
3. **Follow the specific instructions** in that file for formatting, tone, and content gathering

If the communication type doesn't match any existing guideline, ask for clarification or more context about the desired format (you can use `ask_user_question` for structured questions).

## Keywords
3P updates, company newsletter, company comms, weekly update, faqs, common questions, updates, internal comms
