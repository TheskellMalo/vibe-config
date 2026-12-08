# Call script template — call-to-book

The agent never places the call. The agent fills every placeholder below, then hands the script to the user via `ask_user_question` ("please call <number>, read this script, tell me the result"). The user dials and reads it aloud.

## Booking details

- Business: `<business>`
- Phone number: `<number>`
- Service / reservation requested: `<service>`
- Preferred date & time: `<date/time>`
- Fallback slots (2–3, calendar-checked): `<fallback slots>`
- Party size (if applicable): `<party size>`
- Name to give: `<name>`
- Callback number: `<callback number>`
- Insurance carrier & plan (medical / insurance-adjacent only): `<insurance>`
- Voicemail allowed? `<yes/no — leave name and number only if yes>`
- If unreachable: `<retry later / next place on the list / leave a message and report back>`

## Opening line (AI disclosure mandatory — say it plainly, in the same breath as the ask)

"Hi, I'm the user's AI assistant calling on behalf of <name>. I'd like to book <service> for <party size> on <date/time> — or around then if that's not possible."

## During the call

- If my first time isn't available, offer one fallback slot: "Would <fallback slot> work instead?"
- If none of the fallbacks work, get their availability and bring it back to the user — don't book a time the user hasn't seen.
- If they ask for something not in this script — a credit card, a membership number, a preference never mentioned — don't guess: "I'll need to check and call back." Then relay the question to the user via `ask_user_question` and wait.
- If put on hold or in a queue: wait up to 2–3 minutes. After that, hang up and follow the unreachable plan above. Don't sit on hold indefinitely.

## If they refuse AI callers

If the person on the line says they won't take bookings from an AI, or clearly doesn't want to engage: stop immediately, thank them, end the call, and tell the user what happened so they can call themselves.

## Voicemail (only if authorized above)

"Hi, this is a message for <business> from <name>, callback number <callback number>, requesting <service> on <date/time>. Thank you."

## Close

Confirm in one line: place, service, date, time, anything to bring or pay on site (amounts are relayed to the user — never paid or carded by the agent). Keep it brief — this is a phone call, not a conversation.
