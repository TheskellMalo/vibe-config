# Return-path playbook — return-refund

Pick the path with the user via `ask_user_question` (show the top 2 with pros/cons when several exist). The agent prepares everything; the user acts in their own browser, mailbox, or phone.

## Path 1 — Online return portal (preferred when available)

1. `connector_web_search.web_search("<retailer> start a return / return portal")` → use only the retailer's official domain; read the policy page with `connector_web_search.open_url`.
2. `browser.open(return_portal_url)` — the user logs in (sessions kept) and does the clicks. The agent reads the page visible in-app and guides step by step.
3. Fields the agent prepares ready to copy-paste: order number `<order number>`, item `<item>`, reason `<reason>`, account email `<email>`.
4. Shipping label: usually emailed — retrieve with `connector_gmail.search_threads` ("label", retailer name) + `connector_gmail.get_thread`; otherwise the user downloads it in their own browser. Give drop-off instructions: carrier/location and hours via `connector_web_search.web_search`, print vs QR code, packaging, deadline.
5. Never click "finalize"/"submit" for the user — the user clicks; the agent only prepares and reads. Final OK via `ask_user_question` before the user finalizes.

## Path 2 — Email to support

- Find the support address via `connector_web_search.web_search("<retailer> customer service email")`, then `connector_gmail.create_draft`:

  Subject: Return request — order <order number>
  Body: item <item>, ordered <date> for <price>, reason <reason>, requested resolution (refund to original payment / exchange), request for a prepaid return label.

- Send only after the user's explicit OK via `ask_user_question` (consent recap: order number, item, reason, email address shared).

## Path 3 — Phone (only when the retailer requires it) — the user calls

- Fill the script: number `<support number>`, order number `<order number>`, item `<item>`, reason `<reason>`, goal (full refund to original payment, free return shipping).
- Opening line includes AI disclosure: "Hi, I'm the user's AI assistant calling on behalf of <name> about order <order number>."
- **Relay rule:** any offer (partial refund, store credit, discount on next order) is relayed to the user via `ask_user_question` before acceptance — never accepted on the spot.
- Hand off via `ask_user_question`: "Please call <number>, read the script, and tell me any offers they make."
- The agent never dials.

## Path 4 — In-store return

- What to bring: receipt/order confirmation (from `connector_gmail.search_threads` if needed), the item, original packaging, ID.
- Store hours/location: `connector_web_search.web_search("<retailer> store hours <city>")`.
- Optional reminder: `connector_google_calendar.create_event` (after a duplicate check) with the address and the return deadline.

## Fallbacks when out of window / not eligible

Say so clearly, then suggest alternatives: credit-card chargeback for defective items (the user files it in their own banking app — the agent never touches payment), resale, manufacturer warranty. Escalation (supervisor, dispute, social media) is advice only — the user files anything themselves.

## Failure handling

Portal down, item not eligible online, line closed → pivot immediately to the next path; never stall.
