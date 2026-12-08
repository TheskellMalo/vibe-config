---
name: hire-help
description: "Help find and book a service provider for a task — cleaning, handyman, moving, assembly, yard work, painting, errands, pet care. Searches TaskRabbit, Handy, Thumbtack, Care.com and local options via web search, compares 2–3 providers with ratings and prices, prepares the booking text, and the user logs in, confirms, and pays in their own browser."
user-invocable: true
license: Apache-2.0
---

> **Vibe environment**: tools available are `bash` (PowerShell natively; git-bash ships with Git for shell one-liners), `read_file` / `write_file` / `edit`, `run_typescript`, `browser.open`, the connectors `connector_gmail` / `connector_google_calendar` / `connector_google_drive_mcp` / `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question`, and `unified_harness_scratchpad`.
> Golden rule: **the agent never pays, never places a phone call, and never uploads a file by itself** — the user acts in their own browser (`browser.open`, logins kept) while the agent reads the visible page; every consent goes through `ask_user_question`.
> Support files live in this skill's directory (`references/`), referenced by paths relative to it.

# Hire Help

Concierge flow to find and book the right service provider. **Always start completely fresh** — never carry over task details, providers, or scheduling from prior conversation; ask for known details (home address, preferred platforms, past providers, scheduling constraints) via `ask_user_question` at the start. Home address and personal details stay in the conversation only, never in a file or the scratchpad.

**Flow** (one line per step; platform mapping and booking-text template in `references/provider-platforms.md`):

1. Ask what the task is via `ask_user_question` (cleaning, handyman, assembly, moving, yard work, painting, errands, pet care, other); one follow-up if the scope is vague.
2. Ask timing and location via `ask_user_question` (when, where, estimated duration).
3. Ask budget and requirements via `ask_user_question` (budget range, background check, language, experience).
4. Search providers: batch all `connector_web_search.web_search` queries in ONE `run_typescript` (see code mode below), then `browser.open` the relevant platforms; match task → platform per `references/provider-platforms.md`; per provider gather name, rating + review count, price, earliest availability, specialties.
5. Present 2–3 top options via `ask_user_question` (name/platform, rating, price, availability, why a fit) plus one recommendation; if none fits the requested time, suggest alternatives (different date, platform, radius).
6. Prepare the ready-to-paste booking text (template in `references/provider-platforms.md`); `browser.open` the platform — the **user** logs in, pastes the fields, picks the slot.
7. Show a summary card (Markdown table: task, provider + rating, platform, date/time, duration, cost, address, cancellation policy) and get explicit OK via `ask_user_question`; the **user clicks Confirm/pays** in their own browser; re-read the confirmation page for the booking number.
8. Give task-relevant prep tips; if any step fails, offer alternatives immediately without stalling.

## Style de travail (code mode)

- Orchestrer tous les appels indépendants (`connector_web_search.web_search`, lectures de pages, brouillon `connector_gmail`) dans UN SEUL programme `run_typescript` (`Promise.allSettled`) ; filtrer/agrégger/trier dans le bac à sable ; ne renvoyer au contexte qu'un résultat compact (2–3 providers avec les champs utiles).
- Notes intermédiaires (résultats de recherche bruts) dans le scratchpad ; grosses sorties vers des fichiers relus par `read_file` (offset/limit) — jamais de dump brut dans la conversation.

## Guardrails

- **Consent recap before any commitment**: summary card + explicit OK via `ask_user_question`; the agent never confirms a booking, never pays — the user clicks in their own browser.
- **Budget limit**: presented options must fit the stated budget (or "best option"); flag anything above it.
- Home address and personal details stay in the conversation only — never persisted in files or the scratchpad.
- Health-related tasks (e.g. elder care with medical needs): nothing in files/scratchpad, no medication names in web searches, consent lists each shared datum, stop if the provider refuses AI.
- Any message to a provider discloses AI identity when the assistant is the sender ("your AI assistant"); messages go via `connector_gmail.create_draft` / `send_draft` only with explicit OK.
