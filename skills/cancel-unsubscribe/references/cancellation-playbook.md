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
