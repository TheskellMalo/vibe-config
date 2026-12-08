# Cancellation playbook

Reference for `cancel-unsubscribe`. Channels by speed, phone script template (with AI disclosure + stop rule), letter/email template, statement-audit checklist, and recommended responses to retention offers.

## 1. Channels, fastest first

1. **Online self-serve** — account settings / billing portal of the service (`browser.open`; the **user** logs in and clicks; the assistant reads each screen, explains it, recommends responses)
2. **Chat** — the service's website chat / in-app messaging (user types; assistant dictates the message)
3. **Phone** — prepared script below; **the user places the call** (the agent never calls)
4. **Email / mail** — template below (last resort)

## 2. Statement-audit checklist (recurring-charge detection)

Scan the statement file (`read_file`, or parse with `run_typescript`) and flag a charge as **likely recurring** when:
- the same merchant appears 2+ times at a regular interval (monthly/annual), or
- the descriptor contains: `SUBSCRIPTION`, `RECURRING`, `AUTOPAY`, `MONTHLY`, `ANNUAL`, `RENEWS ON`, or
- the merchant is a known subscription service.

Present as a multi-select checklist via `ask_user_question`: merchant → likely service → amount → cadence; flag unsure ones as "could be one-time". Work through the checked ones one at a time; keep a running tally (cancelled / pending / kept).

## 3. Phone script template (user places the call — the agent never calls)

```
NUMBER:            [from web search / official site]
ACCOUNT HOLDER:    [name]
ACCOUNT NO / EMAIL:[as on file]
SERVICE:           [service name]

OPENING (AI disclosure in the same breath — don't bury it):
  "Hello, I'm an AI assistant calling on behalf of [name]. I'd like to
   cancel [service], account [number]."

IF THEY REFUSE AI CALLERS:
  Stop immediately, thank them, end the call, tell the user in the chat
  so they can call back directly themselves.

IVR PATH:          [likely menu keys — from web search / the service's site]

REASON (simple):   "No longer need the service."

REQUEST:           "Please cancel effective [now / end of billing period —
                   per the timing choice confirmed in chat], and give me a
                   confirmation number."

RETENTION OFFER:   If they offer a deal, pause and relay it to the user in
                   the conversation (ask_user_question) before accepting
                   or declining.

BEFORE HANGING UP: confirmation number, representative name, effective
                   date, final charges / refund, access end date.
```

## 4. Email / letter template (draft via `write_file`, approve via `ask_user_question`)

```
Subject: Cancellation request — account [number]

Dear [Company] billing team,

I am writing to request cancellation of [service] on account [number]
(email on file: [email]), effective [immediately / at the end of the
current billing period ending [date]].

Please confirm in writing: the effective date, when access ends, any final
charges or prorated refund, and a confirmation/reference number.

Sincerely,
[Name] · [Phone] · [Address if required]
```

Mailing: exact address from the official site; certified/tracked when proof matters; keep a copy of everything sent.

## 5. Retention offers — relay, never auto-accept

Every retention offer seen on screen (discount, pause, downgrade, "keep it for $X") is relayed to the user via `ask_user_question` before any response. Recommended defaults unless the user says otherwise:
- Discount to keep the service → decline ("please proceed with cancellation") unless the user wants it
- "Pause instead of cancel" → decline for a true cancellation; note it as an option only if the user is unsure
- Save-for-later / downgrade → decline; the goal is cancellation
- guilt/jargon screens → "Yes, cancel" / "No, do not retain my card" as appropriate

## Guardrails

- Tier 3: plan + timing + explicit yes via `ask_user_question` before anything; no implicit yes.
- The agent never cancels, calls, or pays autonomously — user acts in their own browser or places the call with the prepared script.
- AI disclosure spoken/written up front in every call and email; stop immediately if the counterparty refuses AI.
- Identity details and statement contents stay in the conversation — never persisted in files or the scratchpad.
- Health-related subscriptions (e.g. pharmacy): nothing in files/scratchpad, no medication names in web searches, consent lists each shared datum, stop if the provider refuses AI.
- Honest refund expectations before acting; verify the charge details from the original input before starting.

## 6. Detailed step-by-step flow (verbose version)

1. Ask what to cancel via `ask_user_question` — company name, pasted bank/card statement line, URL, billing email, photo/screenshot (`read_file` returns the image), or a full statement file to audit. Extract company, service, account number, cancellation contacts; ask if unclear, don't guess.
2. Confirm the finding via `ask_user_question` ("this is [service] from [company], right?"). Single charge/name → step 4; statement or multi-subscription audit → step 3.
3. **Recurring-subscription audit:** scan the statement (`read_file`, or parse with `run_typescript`) using the checklist in section 2 above; present a multi-select checklist via `ask_user_question` (merchant → likely service → amount → cadence, flag "could be one-time"); work through checked items one at a time (steps 4–9 each), keep a running tally (cancelled / pending / kept).
4. Research the fastest cancellation path and billing terms via `connector_web_search.web_search` / `open_url` + `browser.open` on the service's site (policy is usually public): fastest path (online → chat → phone → email/mail), billing period end date, proration/refund policy, whether cancelling now kills access immediately. Present the best path via `ask_user_question` (top 2 if several, recommend one).
5. Confirm timing via `ask_user_question`: **cancel now** (access ends immediately/on date, refund prorated/none) vs **cancel at end of period** (access until date, no further charges, no refund). State refund expectations honestly up front; get the explicit pick.
6. **Online cancellation:** `browser.open` the service's site; the **user** logs in and navigates while the assistant reads each screen and recommends responses; relay every retention offer via `ask_user_question` (see section 5). If a "call us to cancel" wall appears, pivot to step 7.
7. **Phone cancellation:** the agent never calls. Prepare the script (section 3) — number from web search, account holder, account number/email, reason "no longer need the service", likely IVR path, AI disclosure in the same breath as the request, stop-immediately rule if AI refused. Confirm details via `ask_user_question`; the user places the call and reports back; prepare a backup email/letter (section 4) if needed. During the call, state the request directly; relay any offer to the user before accepting/declining.
8. After confirmation (page or call), show a summary card (Markdown table): service, confirmation number, effective date, access end date, final charges / prorated refund, what to watch for (next statement). Optionally prepare a trace email via `connector_gmail.create_draft` (draft only, never sent without explicit OK, AI disclosure if the assistant is the sender).
9. If cancellation requires a mailed letter or form, draft it with `write_file` and get approval via `ask_user_question`.
10. If any step dead-ends, immediately offer the next-best path without stalling.
