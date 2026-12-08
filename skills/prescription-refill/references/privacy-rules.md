# Privacy rules — health data (PHI) — binding for prescription-refill

1. **Minimum necessary.** Collect and share only the data the pharmacy/prescriber actually asks for. Never volunteer extra health details.
2. **Nothing persisted.** No medication name, Rx number, date of birth, or pharmacy detail in any file, in `unified_harness_scratchpad`, in saved drafts on disk, or in calendar events. Health data live in the conversation (and in the Gmail draft inside the user's own mailbox) only.
3. **No PHI in web search.** `connector_web_search` queries and `open_url` URLs must be generic ("<chain> prescription refill online", "<pharmacy> renewal request email") — never a medication name, Rx number, or patient name. Assume search queries may be logged by the search provider.
4. **Consent before any contact.** One message via `ask_user_question` listing exactly each datum that will be shared (name, DOB, phone, Rx number, …), the channel (portal / email / phone script), and the recipient. No submission, no send, no call hand-off until an explicit "yes". Recap consent again if anything changes (different pharmacy, added datum).
5. **AI-identity disclosure.** Every phone script and every email sent on the user's behalf states plainly that an AI assistant is acting for the user ("I'm the user's AI assistant calling on behalf of <name>", signed accordingly).
6. **Stop if refused.** If the pharmacy says it won't take refill requests from an AI, or can't verify the patient without speaking to them directly: stop immediately, thank them, end the contact, and report back. The user decides whether to call themselves.
7. **Photos.** Bottle/label photos are read with `read_file` (which returns the image itself) and stay in the conversation; the user keeps the file in their own workspace. Do not copy, move, or annotate them into the scratchpad.
8. **Duplicate check.** Before submitting anything, check for an existing identical refill request (recent `connector_gmail.search_threads`, `connector_google_calendar.list_events`) and surface it instead of duplicating.
9. **Budget / payment.** Never enter or relay card details; any copay is paid by the user in their own browser or portal. Amounts are only relayed as information.
10. **If in doubt, ask.** When unsure whether a datum may be shared, ask via `ask_user_question` first.
