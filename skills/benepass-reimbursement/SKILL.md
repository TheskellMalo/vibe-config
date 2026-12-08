---
name: benepass-reimbursement
description: "Submit an expense reimbursement through Benepass (app.getbenepass.com) when the employer uses Benepass as benefits platform. Guides the flow in the user's own browser: the assistant prepares and verifies each screen and fetches the email verification code from Gmail; the user types, uploads the receipt, and clicks Submit."
user-invocable: true
license: Apache-2.0
---

> **Vibe environment**: tools available are `bash` (PowerShell natively; git-bash ships with Git for shell one-liners), `read_file` / `write_file` / `edit`, `run_typescript`, `browser.open`, the connectors `connector_gmail` / `connector_google_calendar` / `connector_google_drive_mcp` / `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question`, and `unified_harness_scratchpad`.
> Golden rule: **the agent never pays, never places a phone call, and never uploads a file by itself** — the user acts in their own browser (`browser.open`, logins kept) while the agent reads the visible page; every consent goes through `ask_user_question`.
> Support files live in this skill's directory (`references/`), referenced by paths relative to it.

# Benepass Reimbursement

Guide the complete Benepass reimbursement flow — login through submission — in the user's own browser. The assistant prepares, reads, and verifies each screen; the user types, uploads, and submits. Verification codes come from Gmail; receipts are read from files the user shares. Screen-by-screen verification map and troubleshooting: `references/benepass-screens.md`.

## Prerequisites

- The email of the Benepass account (or detect it via `connector_gmail.search_threads({ query: 'benepass' })`; if Gmail is unavailable, ask via `ask_user_question`)
- A receipt image/PDF (shared in chat, in the workspace, or on Drive)
- The Gmail connector configured (for the email-code login)

## Workflow

1. **Extract receipt details** (via `read_file` on the shared file, or the Gmail thread): amount, merchant, memo/note, benefit category (infer or ask via `ask_user_question`).
2. **Login**: `browser.open({ url: 'https://app.getbenepass.com' })`; user types email, clicks **"Log in with Email Code"**; assistant fetches the 6-digit code from the most recent Gmail thread (`search_threads` → `get_thread`, "Your verification code is: XXXXXX") and tells the user to type it; wait 3–5 s, then verify the dashboard loaded (greeting, balances). Resend → re-search Gmail for the newest code only.
3. **Start reimbursement**: user clicks **"Get reimbursed"**; assistant confirms both form sections are visible (Select benefit + Enter details).
4. **Select benefit**: user opens the dropdown; assistant lists options, user picks, assistant reads the balance and checks it covers the amount (if too low → ask about another category).
5. **Fill details** (assistant dictates, user types): **clear the amount field first** (select-all, anti-concatenation), type amount without `$`, merchant, note/memo.
6. **Upload receipt**: the user drops the receipt on the visible drop zone / "Browse files" (the file input may be hidden); assistant verifies the "Receipt" label is no longer red, "Files uploaded" shows filename + size, thumbnail visible.
7. **Submit**: assistant presents the full summary (benefit, amount, merchant, memo, receipt filename, remaining balance) via `ask_user_question` and waits for explicit OK; the user clicks **"Submit reimbursement"**; wait ~3 s, re-read the page and verify the confirmation view (State = Pending, Payment method = Reimbursement, Benefit = selected, Outstanding = amount).

## Style de travail (code mode)

Orchestrate the independent connector calls in ONE `run_typescript` program with `Promise.allSettled` — e.g. Gmail `search_threads` for the Benepass code + `search_threads('benepass')` for the account email + Drive `search_files` for the receipt in parallel — then read only the needed thread with `get_thread` and return the compact result (code, amount, filename) to the context. Page reading stays sequential (one screen at a time) since each step depends on the previous one; intermediate notes go to the scratchpad, never raw dumps in the conversation.

## Guardrails

- **Consent recap before every action**: the full summary (benefit, amount, merchant, memo, receipt, remaining balance) is shown and an explicit yes is collected via `ask_user_question` before the user submits. The agent never submits, never pays.
- Always clear the amount field before typing (anti-concatenation, e.g. `32184.99`).
- Use only the **most recent** verification code (resend → re-search Gmail).
- No sensitive data (receipt contents, personal details, health data) is ever written to files or the scratchpad — conversation only.
- If the expense is health-related (e.g., a medical receipt): nothing in files or the scratchpad, no medication names in web searches, the consent prompt lists each piece of data shared, and stop if the provider refuses AI.
- Any prepared script or email discloses AI identity ("your AI assistant").
