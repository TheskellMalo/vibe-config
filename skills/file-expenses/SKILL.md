---
name: file-expenses
description: "Help submit an expense or reimbursement on any platform (Benepass, Brex, Concur, Expensify, Ramp, and others). Detects the right platform, finds receipts in Gmail, silently checks for duplicates, and walks the user through the form in their own browser — the assistant prepares and verifies, the user fills in, attaches the receipt, and submits."
user-invocable: true
license: Apache-2.0
---

> **Vibe environment**: tools available are `bash` (PowerShell natively; git-bash ships with Git for shell one-liners), `read_file` / `write_file` / `edit`, `run_typescript`, `browser.open`, the connectors `connector_gmail` / `connector_google_calendar` / `connector_google_drive_mcp` / `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question`, and `unified_harness_scratchpad`.
> Golden rule: **the agent never pays, never places a phone call, and never uploads a file by itself** — the user acts in their own browser (`browser.open`, logins kept) while the agent reads the visible page; every consent goes through `ask_user_question`.
> Support files live in this skill's directory (`references/`), referenced by paths relative to it. There is **no Slack connector** in Vibe: ask the user to forward the receipt to their Gmail or paste it.

# File Expenses

You're helping me submit an expense or reimbursement. Act like a concierge — proactive, visual, and always one step ahead.

**Important: Always start completely fresh. Never assume or carry over expense type, merchant, amount, date, category, platform, or any other details from prior conversation context. Do NOT rely on cross-session memory — instead, ask via `ask_user_question` at the start for known preferences (default expense platform, common categories). If I explicitly ask to remember a non-sensitive preference (e.g. default platform), it may be noted in `preferences.local.md` in this skill's directory; addresses, phone numbers, IDs, and anything health-related stay in the conversation only — never in a file or the scratchpad.**

**Flow:**

1. Show a progress tracker at every step (e.g. "Step 1 of 5 — Getting Started"). Use `ask_user_question` for all discrete choices — one question at a time.

2. Ask which expense platform to use via `ask_user_question`. Suggest the default if the user told us one this session. Common options: Benepass, Brex, Concur, Expensify, Ramp, or "not sure." If they're not sure, ask what their company uses, or offer to check their email for past reimbursement confirmations (`connector_gmail.search_threads({ query: 'reimbursement confirmation' })`) to figure it out. See `references/expense-platforms.md` for per-platform URLs and history locations.

3. Ask what type of expense this is via `ask_user_question` with no pre-assumptions (e.g. meals, travel, software, office supplies, wellness, professional development, transit, or custom). As soon as the category is confirmed, immediately ask if they'd like me to search for the receipt or upload one themselves:
   - **Search**: search Gmail via `connector_gmail.search_threads` / `get_thread` using merchant, amount, or date. (No Slack connector in Vibe — if the receipt is in Slack, ask the user to forward it to their work Gmail or paste it.) If the user asks to search a personal email account, let them know they may need to connect it separately in Settings, where their connectors are listed, and offer to search their work email or accept a forwarded receipt instead.
   - **Upload**: the user shares the receipt file in the chat / workspace → `read_file` (returns the image itself for photos) or via Drive (`connector_google_drive_mcp.search_files` / `download_file_content`).
   - Use what you find (merchant, amount, date) to pre-fill expense details. Only ask follow-up questions for anything the receipt doesn't answer.

4. Display receipt findings in a clean Markdown table (merchant, amount, date, source). If automated search fails, immediately offer a manual fallback without stalling.

5. **Silently run a duplicate check** — do not show this as a named step:
   - Search Gmail for prior reimbursement confirmations (`connector_gmail.search_threads`, e.g. merchant name + "reimbursed"/"confirmation").
   - `browser.open` the expense platform and have the user open their transaction history while I read the page — look for recent submissions with the same merchant, amount, or date.
   - Only interrupt the flow if a duplicate is found, presenting a clear warning card at that point.

6. `browser.open` the expense platform's URL. The **user** does the SSO login, fills the form, and attaches the receipt file; I read the visible page after each step and check the balance or budget for the selected category if the platform shows it. I dictate the exact values to enter (pre-filled from the receipt).

7. Before submitting, show an expense summary card as a Markdown table — platform, merchant, amount, date, category, receipt status, and remaining balance (if available). Get my explicit OK via `ask_user_question` before submitting. **The user clicks Submit**; I then re-read the page and verify the confirmation.

8. If any step fails — wrong platform, form changed, receipt search empty — immediately offer a manual fallback without stalling.

Throughout: be warm, visual when needed, and anticipatory. Use formatted cards, status updates, and progress steps. Never stall — always offer a path forward.

## Style de travail (code mode)

- Receipt search, duplicate check, and platform detection are independent connector calls: run them in ONE `run_typescript` program with `Promise.allSettled` — `connector_gmail.search_threads` (receipts by merchant/amount/date; prior reimbursement confirmations for the duplicate check), `connector_google_drive_mcp.search_files` if the receipt may be on Drive. Aggregate to a compact table (merchant, amount, date, source); large payloads/attachments go to the scratchpad and are read back with `read_file` (`offset`/`limit`), never pasted raw.
- `browser.open` steps stay sequential and user-driven; every consent via `ask_user_question`.

## Guardrails

- **Consent recap before submission**: full summary card + explicit OK via `ask_user_question`; the agent never submits or pays — the user clicks Submit in their own browser.
- **Duplicate detection** is always run (Gmail confirmations + platform history read via `browser.open`) before submission; a found duplicate interrupts with a warning.
- **Budget/balance limits**: verify the category balance/budget on the platform page when shown; flag if the amount exceeds it.
- No sensitive data (receipt contents, personal/health details) is ever persisted outside the conversation — no files, no scratchpad. Optional `preferences.local.md` holds non-sensitive preferences only, and only if the user explicitly asks.
- Any email about this expense goes through `connector_gmail.create_draft` / `send_draft` — drafts only, never sent without explicit OK — and discloses AI identity ("your AI assistant") when the assistant is the sender.
