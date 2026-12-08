# Provider platforms reference

Reference for `hire-help`. Task → platform mapping, what to search, and what the assistant prepares as ready-to-paste booking text.

## Task → platform mapping

| Task | Best-fit platforms | Search via |
|---|---|---|
| Handyman / repairs | TaskRabbit, Handy, Thumbtack | `connector_web_search.web_search` (e.g. "handyman near [area] TaskRabbit") + `browser.open` on the platform |
| Furniture assembly | TaskRabbit, Handy | same |
| Moving / heavy lifting | TaskRabbit, local movers | same + "movers [area] reviews" |
| Home cleaning (one-time / recurring) | Handy, TaskRabbit, local cleaning services | same |
| Yard work / landscaping | Thumbtack, local | same |
| Painting | Thumbtack, local painters | same |
| Errands / personal assistant | TaskRabbit | same |
| Pet care | Care.com, Rover, local sitters | same |
| Elder / child care | Care.com | same |

## What to gather per provider

- Name and platform
- Rating + number of reviews
- Price (hourly or flat rate)
- Earliest availability
- Specialties relevant to the task

Present 2–3 options via `ask_user_question` with "why a good fit" + one recommendation. If none available at the requested time: suggest different date, different platform, wider radius.

## Ready-to-paste booking text (assistant prepares, user pastes)

```
Task:        [one-line description, e.g. "Assemble IKEA Billy bookcase, 2 units"]
Details:     [what's involved, access, parking, pets, stairs/elevator]
Location:    [address — typed by the user, never stored by the assistant]
Date/time:   [requested slot]
Est. duration: [e.g. "2–3 hours"]
Requirements: [background checked / experience with X / speaks Y]
Contact:     [user's phone/email — entered by the user]
```

## Flow rules

- `browser.open` the platform → the **user** logs in, pastes the prepared text, selects the slot, and clicks Confirm/Pay after the summary card + explicit OK via `ask_user_question`.
- The assistant reads the visible page to verify the booking confirmation number.
- Failures (platform down, area not covered, booking error) → immediate alternatives, no stalling.
- Address and personal details stay in the conversation — never in files or the scratchpad.
