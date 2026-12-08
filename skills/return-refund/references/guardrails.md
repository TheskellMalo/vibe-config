# Guardrails — return-refund (binding)

1. **Never pay.** The agent never clicks "pay", "buy", or "confirm payment", never enters card or bank details anywhere, and never uses a payment capability. All payment and validation clicks are done by the user in their own browser.
2. **Never accept an offer.** Partial refund, store credit, discount, exchange — every offer is relayed to the user via `ask_user_question` and accepted only on an explicit "yes".
3. **Consent before action.** Recap in one message: item, retailer, order number, reason, channel, and exactly which personal data will be shared (email, address, order number). Explicit "yes" via `ask_user_question` before any draft is sent, portal submitted, or call handed off. Final OK via `ask_user_question` before finalizing anything.
4. **The agent never places a phone call** — scripts are prepared and handed to the user, who dials.
5. **AI-identity disclosure** in every call script and every email sent on the user's behalf.
6. **Duplicate check.** Before starting a return, check `connector_gmail.search_threads` and `connector_google_calendar.list_events` for an existing return/refund/tracking number for the same order; if found, surface it and ask instead of duplicating.
7. **Budget limits.** No action that could create a charge, fee, or commitment (restocking fee, paid return-label upgrade, gift-card conversion) without the exact amount relayed and an explicit "yes". Default goal: refund to original payment, free return shipping when the policy allows.
8. **No sensitive data persisted.** Receipts, photos, order details, and addresses stay in the conversation and in the user's own mailbox/drive; nothing goes into files or `unified_harness_scratchpad` beyond non-sensitive preferences.
9. **Photos/screenshots** are read with `read_file` (it returns the image itself); the user keeps the file in their own workspace.
10. **Escalation is advice only** (supervisor, credit-card dispute, social media) — the user files anything themselves.
