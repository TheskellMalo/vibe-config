---
name: prescription-refill
description: Load when the user wants to refill a prescription. Prepares the refill via the pharmacy's online portal or an email draft to the pharmacy/prescriber; when phone is the only path, a ready-to-read call script the user places themselves — the agent never calls. Accepts a medication name, Rx number, or bottle photo (read_file). Health data stays in the conversation, never in files or the scratchpad.
user-invocable: true
license: Apache-2.0
---

> **Vibe environment**: tools here are `bash` (PowerShell; git-bash for .sh), `read_file`/`write_file`/`edit`, `run_typescript`, `browser.open` (user's own browser, logins kept), connectors `connector_web_search`, `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, plus `agents.spawn`, `start_session`, `ask_user_question`, `unified_harness_scratchpad`. Golden rule: the agent never pays, never places a phone call, never uploads a file by itself — the user acts in their own browser or on their own phone; use `ask_user_question` for every consent.

# Prescription refill — concierge flow

Refill a prescription calmly, thorough, one step ahead of what the pharmacy will ask. **This involves health information (PHI)**: the binding privacy rules are in `references/privacy-rules.md` — in short: minimum necessary data, no medication name ever in a web search, no health data in any file or the scratchpad, explicit consent listing each shared datum before any contact, AI-identity disclosure in every script and email, stop immediately if the pharmacy refuses AI requests. Contact templates for every path: `references/pharmacy-contact-templates.md`.

**Hard rules (non-negotiable):**

- The agent **never places a phone call or navigates an IVR** — phone paths become a filled-in script (in `references/pharmacy-contact-templates.md`) handed to the user via `ask_user_question`.
- **Consent before contact, always** — one message recapping exactly what will be shared, explicit yes required; nothing submitted, sent, or handed off before that.
- **Duplicate check** — before submitting a refill, check recent `connector_gmail.search_threads` and `connector_google_calendar.list_events` for an already-submitted identical refill; surface it instead of duplicating.
- **Nothing persisted** — no medication names, Rx numbers, dates of birth, or pharmacy details in files, the scratchpad, or calendar events; drafts live in `connector_gmail.create_draft` inside the user's own mailbox; details live in the conversation only.
- **Always start completely fresh** — never carry over medication names, Rx numbers, pharmacy details, or dosage from prior conversations; DO reuse identity details the user already shared in this conversation (name, DOB, phone, preferred pharmacy) — without writing them to disk.

## Flow (one line per step)

1. Ask what to refill via `ask_user_question` — medication name, Rx number, a bottle/label photo (drop the image in the workspace; `read_file` returns the image itself), or "the one I ran out of"; extract medication, strength, Rx number, pharmacy.
2. **Confirm exactly what is requested** via `ask_user_question` — refill the same Rx / change dosage / new prescription (the last two need the prescriber, not just the pharmacy — offer a `connector_gmail.create_draft` email to them).
3. Gather everything the pharmacy will ask for **before any contact** (name on file, DOB, phone, pharmacy name+location, Rx number or medication+strength, pickup/delivery/mail) via `ask_user_question`.
4. Find the fastest refill path with `connector_web_search.web_search` — generic queries only, never a medication name: online portal/app → email or web form → IVR line (script for the user) → staff call (script for the user) → prescriber; silently line up a fallback.
5. Present the plan via `ask_user_question` in one short message listing **exactly which data will be shared** (what, where, how, which info, pickup preference) — explicit go-ahead required before any contact.
6. **If online:** `browser.open(portal_url)` — the user logs in and enters details in their own browser; the agent reads the page visible in-app and supplies fields ready to copy-paste; on "no refills remaining" / "Rx not found", don't retry — pivot to email/phone to find out why.
7. **If phone (the user places the call):** fill in the IVR or staff script from `references/pharmacy-contact-templates.md` (opening line with AI-identity disclosure), hand it over via `ask_user_question` and ask the user to report stock, ready time, copay, refills remaining; stop immediately if they refuse AI requests; never guess missing data (insurance ID, prescriber name) — relay the question to the user.
8. **If the Rx moved / has no refills left / is out of stock:** relay to the user and ask before contacting a new pharmacy; for no refills left, ask whether the pharmacy will contact the prescriber or prepare a `create_draft` to the prescriber; bring options back via `ask_user_question` — never decide for the user.
9. Show a summary card (markdown block): medication+strength, pharmacy+location, status, pickup/delivery details, copay, anything the user must do — health data stays in this conversation, never in a file.
10. On any failure (portal down, line busy, pharmacy closed) pivot immediately to the next-best path without stalling.

## Style de travail (code mode)

- Orchestrer tous les appels indépendants (duplicate check `connector_gmail.search_threads` + `connector_google_calendar.list_events`, recherches web génériques) dans UN SEUL programme `run_typescript` avec `Promise.allSettled` ; filtrer dans le bac à sable et ne renvoyer au contexte que le résultat compact (ex. « aucun doublon » ou l'id du thread existant).
- Jamais de données de santé dans les fichiers, le scratchpad ou les requêtes web ; ne jamais coller de dump brut (threads, pages de portail) dans la conversation — résumer.

Throughout: be warm and precise. Medication details are not a place for approximation — if you're not certain about a name, a dose, or a number, ask. One accurate request beats five sloppy ones.
