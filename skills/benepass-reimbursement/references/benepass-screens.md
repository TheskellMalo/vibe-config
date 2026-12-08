# Benepass screen-by-screen map

Reference for `benepass-reimbursement`. For each screen: how the user gets there (in their own browser via `browser.open`), and what the **assistant verifies by reading the visible page** afterwards.

| # | Screen | How the user gets there | What the assistant verifies on the page |
|---|---|---|---|
| 1 | Login — email entry | `browser.open({ url: 'https://app.getbenepass.com' })`; user types email | Email field filled; two options visible: "Log in with G-Suite" / "Log in with Email Code" |
| 2 | Verification code | User clicks "Log in with Email Code"; code fetched via `connector_gmail.search_threads({ query: 'from:benepass verification code' })` + `get_thread` | 6 input boxes shown; after the user types the 6 digits the page auto-submits; if expired, user clicks "Didn't receive it? Resend" and the assistant re-searches Gmail for the newest code |
| 3 | Dashboard | Auto-loads after code (wait 3–5 s) | Greeting, account balances, insights cards → login success; if redirected to login → session expired → restart at screen 1 |
| 4 | Reimbursement form | User clicks "Get reimbursed" in the left sidebar | Two sections visible: "Select benefit" dropdown + "Enter details" (amount, merchant, note, receipt) |
| 5 | Benefit dropdown | User opens "Select benefit" | List of benefit options (varies by employer); displayed balance for the selected benefit ≥ amount. If balance too low → report + `ask_user_question` for another category |
| 6 | Details form | User fills fields; assistant dictates exact values | Amount field cleared first (select-all), then amount typed **without `$`** (anti-concatenation); merchant; note/memo |
| 7 | Receipt upload | User drops the receipt file on the drop zone / "Browse files" (the underlying file input may be hidden — the visible drop zone is what the user uses) | "Receipt" label no longer red; "Files uploaded" section shows filename + size; thumbnail preview visible |
| 8 | Pre-submit summary | Assistant shows summary via `ask_user_question` (benefit, amount, merchant, memo, receipt filename, remaining balance) | **Explicit OK collected before anything is submitted** — the user then clicks "Submit reimbursement" |
| 9 | Confirmation | Auto-redirect after submit (wait ~3 s) | Expense details view: State = **Pending**, Payment method = **Reimbursement**, Benefit = selected name, Outstanding amount = submitted amount → report confirmation |

## Notes

- Never submit, type, click, or upload on the user's behalf — the user acts in their own browser while the assistant reads the page.
- Always use the most recent verification code only.
- No receipt contents or personal data are written to files or the scratchpad.

## Troubleshooting

### Session expired

Restart from screen 1 (login) when errors occur or the page redirects to login; re-search Gmail for a fresh code.

### Verification code not working

User clicks "Didn't receive it? Resend", waits a few seconds, assistant re-searches Gmail and picks the newest code.

### Amount field quirk

Always select-all in the amount field before typing the new amount — avoids concatenation (e.g., `32184.99`).

### Upload not registering

1. Assistant re-reads the page to locate the drop zone / any file input
2. User re-attaches the receipt file
3. Verify the "Files uploaded" section appears after upload

### Benefit balance too low

If the selected benefit lacks sufficient balance, report it and ask via `ask_user_question` whether to use a different benefit category.
