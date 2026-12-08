# Pharmacy contact templates — prescription-refill

The agent never dials and never navigates an IVR itself. The agent fills these templates, then hands them to the user (via `ask_user_question`) to use in their own browser, mailbox, or phone.

**Reminder:** all web searches about this must stay generic — never put a medication name, Rx number, or patient name into `connector_web_search` queries or URLs, and never into files or the scratchpad. See `references/privacy-rules.md`.

## A. Email / web-form template to the pharmacy

Subject: Prescription refill request — Rx <rx number>

Hello,
I'm writing to request a refill of my current prescription:
- Name (as on file): <full name>
- Date of birth: <DOB>
- Phone on the account: <phone>
- Rx number: <rx number> (or: medication <medication name> and strength <strength> so you can look it up)
- Pickup / delivery / mail: <preference>

Please confirm whether the refill is submitted, whether anything is out of stock, the expected ready date, any copay, and how many refills remain. If a new authorization from my prescriber is needed, let me know whether you will contact them or whether I should.

Thank you,
<full name>

The agent prepares this with `connector_gmail.create_draft`; it is sent only after the user's explicit OK via `ask_user_question`.

## B. Email draft to the prescriber (new authorization needed)

Subject: Request for new prescription authorization — <medication> <strength>

Hello Dr. <prescriber>,
I'm requesting a new authorization / renewal for <medication> <strength>, Rx <rx number>, currently held at <pharmacy name, location>. The pharmacy reports no refills remaining (or: the Rx was transferred).
Please send the new prescription to <pharmacy> or let me know what you need from me.

Thank you,
<full name>
<phone>

## C. Automated refill line (IVR) script — the user calls

Number: <number>

1. Dial <number>. When the IVR answers, choose the language, then "refill a prescription" (usually "press 1" or say "refill").
2. Enter the Rx number: <rx number> followed by #.
3. Confirm patient identity when prompted: full name <full name>, date of birth <DOB> (MM/DD/YYYY).
4. Confirm the phone number on file: <phone>.
5. Choose pickup / delivery / mail: <preference> — follow the prompts.
6. Listen for the confirmation: refill submitted, expected ready date/time, copay if any, refills remaining.
7. If the IVR says "no refills remaining" or "Rx not found," do not retry — note the exact message and report it; the agent will pivot to the pharmacy by email or to the prescriber.
8. If a human takes over at any point, switch immediately to template D and say its opening line.

## D. Call to pharmacy staff — the user calls (AI disclosure mandatory, first sentence)

Number: <number>

Opening: "Hi, I'm the user's AI assistant calling on behalf of <full name> to request a refill on Rx <rx number>."

Then:
- "Could you confirm the refill status — is it in stock, and when will it be ready?"
- "What is the copay, and how many refills remain on this prescription?"
- "How should it be fulfilled — pickup, delivery, or mail?" → <preference>
- If they ask for something not prepared (insurance member ID, a secondary phone, the prescriber's name): "I'll need to check and call back." Do not guess. End politely and relay the question to the user.

**Stop rule:** if they say they won't take refill requests from an AI, or can't verify the patient without speaking to them directly — stop immediately, thank them, hang up, and report back so the user can call themselves.

One call per pharmacy: gather stock, ready time, copay, and refills remaining before hanging up. Keep it brief.

## E. Checklist — data to gather before any contact

- Full name (as the pharmacy has it on file)
- Date of birth
- Phone number on the account
- Pharmacy name and location
- Rx number (or medication name + strength)
- Pickup / delivery / mail preference
- Insurance member ID (only if the pharmacy asks — gather it via `ask_user_question` at that moment; never store it in a file)

Keep all of this in the conversation only — never in a file, never in the scratchpad.
