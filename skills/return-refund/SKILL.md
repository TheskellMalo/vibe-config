---
name: return-refund
description: Load when the user wants to return an item or get a refund. Identifies the item (order emails via connector_gmail or a photo/screenshot via read_file), researches the policy, and prepares the best path — online portal (browser.open, the user clicks), email draft, in-store, or a call script the user places. Never pays, never enters card details, never accepts an offer, never calls autonomously.
user-invocable: true
license: Apache-2.0
---

> **Vibe environment**: tools here are `bash` (PowerShell; git-bash for .sh), `read_file`/`write_file`/`edit`, `run_typescript`, `browser.open` (user's own browser, logins kept), connectors `connector_web_search`, `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, plus `agents.spawn`, `start_session`, `ask_user_question`, `unified_harness_scratchpad`. Golden rule: the agent never pays, never places a phone call, never uploads a file by itself — the user acts in their own browser or phone while the agent reads the page; use `ask_user_question` for every consent.

# Return / refund — concierge flow

Help the user return an item or get a refund, advocating the easiest path. **Binding guardrails:** `references/guardrails.md` — in short: never pay, never enter card details, never accept an offer, never place a call, explicit "yes" via `ask_user_question` before any send/submit/call hand-off and before finalizing anything. Per-path checklists: `references/return-path-playbook.md`.

**Always start completely fresh** — never carry over item details, retailers, or return context from prior conversations; DO reuse details already shared in this conversation (shipping address, refund preference, retailer accounts), kept out of files (scratchpad only for non-sensitive preferences).

## Flow (one line per step)

1. Ask what to return via `ask_user_question` — item+retailer named directly, a screenshot/photo of an order confirmation or charge (`read_file` returns the image), or "that thing I just got" → then search recent emails (`connector_gmail.search_threads`: "order confirmation", "shipped", "receipt" + retailer) and read promising threads (`connector_gmail.get_thread`); extract item, retailer, order number, date, price.
2. Confirm the details via `ask_user_question` ("[item] from [retailer], ordered [date] for [price] — right?").
3. Ask the reason for return via `ask_user_question` (doesn't fit / defective / not as described / changed mind / late / other) — it drives eligibility, return-shipping cost, and replacement offers.
4. Research the official return policy (`connector_web_search.web_search` + `open_url` on the retailer's official domain): window, conditions, refund method, who pays return shipping, drop-off options; if out of window or ineligible, say so and suggest alternatives (chargeback filed by the user in their own banking app, resale, manufacturer warranty).
5. Present the best path via `ask_user_question` per `references/return-path-playbook.md` (top 2 with pros/cons if several), with the consent recap (order number, item, reason, email/address shared) — explicit yes before anything is sent or submitted.
6. **If online:** `browser.open(return_portal_url)` — the user logs in and clicks in their own browser; the agent reads the page visible in-app and supplies item/reason/order number ready to copy-paste; label usually emailed (retrieve via `connector_gmail.search_threads`) — then give drop-off instructions (carrier hours via web_search, print vs QR, packaging, deadline).
7. **If by phone (the user calls):** confirm script details via `ask_user_question`, hand over the filled script from `references/return-path-playbook.md` (path 3, AI-disclosure opening line) — relay every offer via `ask_user_question` before acceptance; the agent never dials.
8. **If in-store:** what to bring (receipt from gmail if needed, item, original packaging, ID) + store hours/location via web_search; optional calendar reminder via `connector_google_calendar.create_event` after a duplicate check.
9. Show a final summary card (item, retailer, method, label status, expected refund amount/method, timeline, tracking) — explicit OK via `ask_user_question` before finalizing anything.
10. On any failure (portal error, not eligible online, line closed) pivot immediately to the next-best path. Escalation (supervisor, dispute, social media) is advice only — the user files anything themselves.

## Style de travail (code mode)

- Orchestrer tous les appels indépendants (recherche de commande dans `connector_gmail.search_threads`, duplicate check `connector_google_calendar.list_events`, recherches web sur la policy) dans UN SEUL programme `run_typescript` avec `Promise.allSettled` ; filtrer/trier dans le bac à sable et ne renvoyer que le résultat compact (commande trouvée : retailer, order #, date, prix — ou « rien trouvé »).
- Ne jamais coller de dump brut (threads, pages) dans la conversation ; notes intermédiaires dans le scratchpad (jamais de données sensibles : reçus, adresses, détails de commande restent dans la conversation/mailbox de l'utilisateur).
