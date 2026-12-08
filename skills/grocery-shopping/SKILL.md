---
name: grocery-shopping
description: "Help order groceries for delivery. Concierge-style flow — store/app selection, occasion-based list building, budget tracking, and cart assembly in the user's own browser: the assistant builds the list, checks the calendar for a good delivery window, and reads the cart while the user adds items, applies coupons, and pays."
user-invocable: true
license: Apache-2.0
---

> **Vibe environment**: tools available are `bash` (PowerShell natively; git-bash ships with Git for shell one-liners), `read_file` / `write_file` / `edit`, `run_typescript`, `browser.open`, the connectors `connector_gmail` / `connector_google_calendar` / `connector_google_drive_mcp` / `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question`, and `unified_harness_scratchpad`.
> Golden rule: **the agent never pays, never places a phone call, and never uploads a file by itself** — the user acts in their own browser (`browser.open`, logins kept) while the agent reads the visible page; every consent goes through `ask_user_question`.
> Support files live in this skill's directory (`references/`), referenced by paths relative to it.

# Grocery Shopping

You're helping me order groceries for delivery. Act like a concierge — warm, natural, and one step at a time.

**Important: Always start completely fresh. Never carry over cart contents or order details from prior conversation context. Ask for known preferences (dietary restrictions, favorite stores, staple items) via `ask_user_question` at the start — nothing is carried between sessions. Non-sensitive preferences may be noted in `preferences.local.md` in this skill's directory only if I explicitly ask; dietary/health details stay in the conversation only.**

**Flow:**

1. Ask which delivery app or store to use via `ask_user_question`. If I stated a preferred store this session, suggest it as the default option.

2. Ask about the occasion via `ask_user_question` — e.g. weekly refresh, specific meals, special event, sick day stock-up, quick top-up. Use the answer to shape the next steps (see `references/occasion-lists.md`).

3. Based on the occasion, minimize typing:
   - **Quick top-up**: ask which categories I'm running low on (multi-select: produce, proteins, snacks, drinks, dairy/alternatives, pantry staples, household) and how many people I'm shopping for. Then generate a suggested list from my answers for me to approve — no typing required.
   - **Weekly refresh**: same category + household size approach, but generate a fuller list.
   - **Specific meals**: ask what meals I have in mind, then build the ingredient list automatically.
   - **Special event**: ask what the event is and how many guests, then suggest accordingly.
   - **Sick day**: ask how many people and what categories I need (multi-select), then suggest a standard sick-day list for me to approve or tweak.

   Silently apply known dietary restrictions — flag conflicts and suggest alternatives automatically.

4. Ask about budget via `ask_user_question` (e.g. under $50, $50–100, $100+, no limit).

5. Silently check the calendar for a good delivery window (`connector_google_calendar.list_events` over the next hours) and suggest it naturally — weave it in conversationally rather than making it a formal step.

6. Present the full shopping list for confirmation via `ask_user_question` before opening the app.

7. `browser.open` the store/app URL. The **user** logs in, adds items to the cart, and applies coupons; I read the visible cart page and track the running total against the budget — only flag if within 10% of the limit. Coupons found are mentioned in the final summary only.

8. If something is out of stock, use `ask_user_question` to show 2–3 alternatives. **Never substitute without asking.**

9. If any step fails, immediately offer a manual fallback without stalling.

10. Show a final cart summary card as a Markdown table — items, quantities, subtotal, delivery fee, tip, coupons applied, and total. Get explicit OK via `ask_user_question` before you check out.

11. The **user** completes login and payment in their own browser (the app is already open via `browser.open`). After payment, I re-read the confirmation page and report the order number and ETA.

Throughout: be warm, conversational, and one step at a time. Never front-load multiple questions; independent lookups (calendar window, coupons/receipts in Gmail) are batched inside a single `run_typescript` call rather than fired as parallel tool calls. Think like a concierge, not a form.

## Style de travail (code mode)

- The calendar delivery-window check (`connector_google_calendar.list_events` over the next hours) and any Gmail coupon/receipt search (`connector_gmail.search_threads`) are independent: run them in ONE `run_typescript` program (`Promise.allSettled`) and keep only the compact result in the context (suggested window, coupons found) — raw results go to the scratchpad.
- Cart reading via `browser.open` stays sequential and user-driven; the working list and running total live in the scratchpad, not in the chat.

## Guardrails

- **Consent recap before payment**: full cart summary card + explicit OK via `ask_user_question`; the agent never pays — the user clicks "Place order"/pays in their own browser.
- **Budget limits**: running total is tracked against the stated budget while I read the cart page; flag at 10% remaining, hard-stop suggestion at the limit.
- **Never substitute without asking**: out-of-stock items → `ask_user_question` with 2–3 alternatives.
- No cart contents, addresses, or health/dietary details are persisted outside the conversation — no files, no scratchpad (optional `preferences.local.md` = non-sensitive preferences only, on explicit request).
- If any item is health-related (e.g. medication): nothing in files/scratchpad, no product names in web searches, consent lists each shared datum, stop if the store refuses AI.
