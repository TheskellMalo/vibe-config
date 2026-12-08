# Expense platforms reference

Reference for `file-expenses`. Per platform: entry URL, where the user finds the transaction history (duplicate check — the assistant reads it via `browser.open` while the user navigates), typical form fields, and where the category balance/budget is shown.

| Platform | URL (open with `browser.open`) | Transaction history (duplicate check) | Typical fields | Balance / budget |
|---|---|---|---|---|
| Benepass | https://app.getbenepass.com | "Get reimbursed" → submitted reimbursements list | Benefit dropdown, amount (no `$`), merchant, note, receipt upload | Benefit balance shown in the dropdown and on the dashboard |
| Brex | https://app.brex.com | "Expenses" → history / submitted expenses | Amount, merchant, date, category (memo), receipt upload | Card limit / category budgets in dashboard (if enabled) |
| Concur | https://www.concursolutions.com (or employer SSO portal) | "Expense Reports" → report history | Report type, expense type, amount, date, merchant, receipt | Budget/policy warnings appear on the form itself |
| Expensify | https://www.expensify.com | "Reports" → submitted reports | Amount, merchant, date, category, receipt (SmartScan) | Category budgets / approval warnings on submit |
| Ramp | https://app.ramp.com | "Expenses" → history | Amount, merchant, date, category, receipt upload | Category spend limits shown on the card/expense |
| Not sure | — | — | Ask what the company uses, or infer from Gmail: `connector_gmail.search_threads({ query: 'reimbursement confirmation' })` | — |

## Notes

- SSO login is always done by the **user** in their own browser; the assistant reads the page after each step.
- If the user's personal email isn't connected, they can connect it in Settings (connectors list) or forward the receipt to their work email.
- Receipts: shared file → `read_file`; on Drive → `connector_google_drive_mcp.search_files` / `download_file_content`; in Gmail → `connector_gmail.search_threads` / `get_thread` (+ `get_attachment`).
- No Slack connector in Vibe — ask the user to forward Slack receipts to Gmail or paste them.
- Duplicate check: same merchant + amount + date in Gmail confirmations **and** in the platform history → warning card before any submission.
