# Phone script template + mail/letter templates

Reference for `file-form`. Vibe has **no telephony**: the agent never places a call. It prepares the script, confirms details with the user via `ask_user_question`, and the **user places the call** and reports back.

## 1. Phone / IVR call script template

Fill every placeholder before the call. Confirm the filled script with the user via `ask_user_question`.

```
NUMBER TO CALL:        [phone number found via connector_web_search / official site]
ACCOUNT HOLDER:        [full legal name]
ACCOUNT / CASE NO.:    [number from the letter or portal]
EMAIL ON FILE:         [email]
REASON (keep simple):  "I'm calling about [task, e.g. my parking ticket / jury duty
                        summons / permit application] — reference [number]."

OPENING (say the AI disclosure in the same breath — don't bury it):
  "Hello, I'm an AI assistant calling on behalf of [name]. I'd like to
   [request / submit / confirm] [task] for account [number]."

IF THEY REFUSE AI CALLERS:
  Stop immediately, thank them, end the call politely, and tell the user
  in the chat so they can call directly themselves.

LIKELY IVR PATH (fill in after checking the agency's site / web search):
  [e.g. "Press 1 for English → 2 for [billing/payments/other] → 3 to speak
   to a representative" — or "say 'representative' repeatedly"]

QUESTIONS TO EXPECT + ANSWERS:
  - Identity verification (DOB / address / last 4 of ID): [answers from the
    user's confirmed details]
  - "What is this regarding?": [one-line reason]
  - "What outcome do you want?": [e.g. "pay the ticket", "request a
    postponement to [date]", "contest the charge", "confirm my application
    was received"]

REQUEST (state it directly):
  "Please [action] on account [number], and give me a confirmation or
   reference number."

BEFORE HANGING UP, NOTE:
  - Confirmation / reference number: ______
  - Name of the representative: ______
  - What was promised and by when: ______
  - Any fee charged: ______

IF THE LINE IS CLOSED / NO ANSWER: fall back to the next-best path
  (online portal, email, or mail) without stalling.
```

## 2. Mail / letter templates (draft with `write_file`, review via `ask_user_question`)

### Postponement request (e.g. jury duty)

```
[User's full name]
[Address]
[City, State ZIP]
[Date]

[Court / Agency name]
[Court address]

Re: [Case / summons number] — request for postponement

Dear Clerk of the Court,

I am writing regarding the summons referenced above, received on [date].
For the reason stated below, I respectfully request a one-time postponement
of my service date of [date] to [requested date].

Reason: [brief reason — work conflict / medical / caregiving / travel]

I understand the court's scheduling needs and will appear on the rescheduled
date. Please confirm the new date in writing.

Sincerely,
[User's signature]
[User's name]
[Phone] · [Email]
```

### Contesting a ticket

```
Re: Citation No. [number] issued [date] — formal contest

Dear [Agency],

I contest the above citation on the following grounds: [reason — e.g. the
signage was obscured / I was not the driver / mitigating circumstance].
Enclosed: [photos, receipts, witness statement — list each attachment].

I request an administrative review / hearing. Please confirm receipt of this
contest and the deadline for my response.

Sincerely, [name / signature / contact]
```

### Request for missing information

```
Re: [Case / reference number]

Dear [Agency],

I am following up on [task] submitted on [date]. To complete my file, please
confirm whether you still need the following: [list].

Please send any response to [email / address]. Thank you.

Sincerely, [name / signature / contact]
```

## Mailing instructions checklist

- Send to the exact address on the official letter/portal (verify via `connector_web_search`).
- Certified / tracked mail when the deadline matters or proof is required.
- Correct postage; keep a copy of everything sent (`write_file` draft kept in the workspace).
- Note the response deadline in the summary card.

## Guardrails

- Never place the call autonomously — script + `ask_user_question` + user calls.
- AI disclosure spoken up front in every call; stop immediately if the counterparty refuses AI.
- Personal details stay in the conversation; drafts with placeholders only get filled values from the user during this session and are shared back for review before sending.
- If the matter is health-related: no medication names in web searches, consent lists each datum shared, nothing persisted outside the conversation, stop if the provider refuses AI.
