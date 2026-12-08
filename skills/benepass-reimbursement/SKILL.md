---
name: benepass-reimbursement
description: "Submit an expense reimbursement through Benepass (app.getbenepass.com) when the user's employer uses Benepass as their benefits platform. Guides the full flow in the user's own browser: the assistant prepares and verifies each screen and fetches the email verification code from Gmail, the user types, uploads the receipt, and clicks Submit. Handles login, benefit selection, form filling, receipt upload, and submission."
user-invocable: true
license: Apache-2.0
---

> **Vibe environment**: tools available are `bash` (PowerShell natively; git-bash ships with Git for shell one-liners), `read_file` / `write_file` / `edit`, `run_typescript`, `browser.open`, the connectors `connector_gmail` / `connector_google_calendar` / `connector_google_drive_mcp` / `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question`, and `unified_harness_scratchpad`.
> Golden rule: **the agent never pays, never places a phone call, and never uploads a file by itself** — the user acts in their own browser (`browser.open`, logins kept) while the agent reads the visible page; every consent goes through `ask_user_question`.
> Support files live in this skill's directory (`references/`), referenced by paths relative to it.

# Benepass Reimbursement

Guide the complete Benepass reimbursement flow — from login through submission — in the user's own browser. The assistant prepares, reads, and verifies each screen; the user types, uploads, and submits. Verification codes are fetched from Gmail; receipts are read from files the user shares. See `references/benepass-screens.md` for the screen-by-screen map of what to verify visually.

## How this works in Vibe (graceful degraded mode)

- `browser.open({ url: 'https://app.getbenepass.com' })` opens Benepass in the user's real browser (sessions and logins kept). The user clicks and types; after each action the assistant reads the visible page and verifies the result.
- The agent never types into, clicks, or uploads to a page, and never submits anything. Every submission ends with an explicit OK via `ask_user_question`, and the user clicks **"Submit reimbursement"** themselves.
- Verification codes: `connector_gmail.search_threads({ query: 'from:benepass verification code' })` → `connector_gmail.get_thread({ threadId })` → look for "Your verification code is: XXXXXX" in the most recent email only.
- Receipt: ask the user to share the receipt file (photo, screenshot, or PDF) in the chat or point to its path in the workspace — `read_file` returns the image itself for image files — to extract details; or find it on Drive via `connector_google_drive_mcp.search_files` / `download_file_content`. The actual upload into the web form is done by the user on the page's drop zone; the assistant describes where it is and verifies the result on the page.

## Prerequisites

- The email of the Benepass account (or detect it via `connector_gmail.search_threads({ query: 'benepass' })`; if Gmail is unavailable, ask for it via `ask_user_question`)
- A receipt image/PDF (shared in chat, in the workspace, or on Drive)
- The Gmail connector configured (for the email-code login)

---

## Step 1: Extract Receipt Details

Before navigating to Benepass, extract the key details from the receipt (via `read_file`, or from the Gmail thread if the receipt arrived by email):

- **Amount** (e.g., $84.99)
- **Merchant** (e.g., Verizon, DoorDash, Lyft)
- **Memo/Note** — apply the provided memo, or default to a short description (e.g., "Home wifi", "Lunch", "Ride to office")
- **Benefit category** — select the specified category; infer from context when confident, otherwise ask via `ask_user_question` (see Step 4)

---

## Step 2: Login to Benepass

### 2a. Navigate and enter email

- `browser.open({ url: 'https://app.getbenepass.com' })`
- The user clicks the email input field and types the email address
- Two login options appear: **"Log in with G-Suite"** and **"Log in with Email Code"** — the user clicks **"Log in with Email Code"**

### 2b. Fetch verification code from Gmail

Wait for the "Enter verification code" prompt with 6 input boxes.

```
connector_gmail.search_threads({ query: 'from:benepass verification code' })  # most recent first
connector_gmail.get_thread({ threadId: <id> })
```

- Extract the 6-digit code ("Your verification code is: XXXXXX")
- Tell the user the code to type into the verification input — the page auto-submits after all 6 digits are entered
- Wait 3–5 seconds for the dashboard to load

### 2c. Verify login success

Read the page: the dashboard should show a greeting, account balances, and insights cards.

**Expired verification codes**: the user clicks "Didn't receive it? Resend", waits a few seconds, and the assistant searches Gmail again for the newer code (most recent email only).

---

## Step 3: Start Reimbursement

- The user clicks the **"Get reimbursed"** button in the left sidebar
- The reimbursement form loads with two sections: 1. **Select benefit** (dropdown), 2. **Enter details** (amount, merchant, note, receipt) — the assistant reads the page to confirm both sections are visible

---

## Step 4: Select Benefit

- The user clicks the **"Select benefit"** dropdown; the assistant reads the page and lists the available options (categories vary by employer)
- The user selects the chosen category (infer from context when confident, otherwise ask via `ask_user_question`)
- The assistant reads the displayed balance for the selected benefit and checks it covers the reimbursement amount

---

## Step 5: Fill in Details

The assistant dictates the exact value for each field; the user clicks the field and types.

### Amount field

**CRITICAL**: The user must clear any pre-populated value before typing.

- Select all existing text in the amount field (e.g., triple-click to select)
- Type the correct amount (e.g., `84.99`)
- Do NOT include the `$` sign — enter just the number

### Merchant field

- Type the merchant name (e.g., `Verizon`, `DoorDash`, `Lyft`)

### Note field (optional but recommended)

- Type the memo (e.g., `Home wifi`, `Lunch`, `Ride to office`)

---

## Step 6: Upload Receipt

**CRITICAL**: The form's file input can be a **hidden element** — in the browser the user simply uses the visible **drop zone** ("drag & drop or browse"). The assistant cannot attach files; the user does it.

1. The assistant reads the page and points to the receipt drop zone / "Browse files" button
2. The user attaches the receipt file there (source: file shared in chat/workspace, or downloaded from Drive)
3. After upload, the assistant reads the page and verifies:
   - The **Receipt** label is no longer red (it was red before upload)
   - A "Files uploaded" section appears showing the filename and size
   - A thumbnail preview of the receipt is visible

---

## Step 7: Submit

- The user scrolls to the **"Submit reimbursement"** button
- **Before any submit**, the assistant presents a summary via `ask_user_question` and waits for explicit approval:
  - Benefit category
  - Amount
  - Merchant
  - Memo/note
  - Receipt filename
  - Remaining benefit balance after this submission
- The user clicks **"Submit reimbursement"**
- Wait ~3 seconds, then the assistant re-reads the page

### Verify submission success

The page redirects to an expense details view. The assistant verifies and reports:

- **State**: Pending
- **Payment method**: Reimbursement
- **Benefit**: the selected benefit name
- **Payout progress**: Outstanding amount = the submitted amount

---

## Guardrails

- **Consent recap before every action**: the full summary (benefit, amount, merchant, memo, receipt, remaining balance) is shown and an explicit yes is collected via `ask_user_question` before the user submits. The agent never submits, never pays.
- Always clear the amount field before typing (anti-concatenation, e.g. `32184.99`).
- Use only the **most recent** verification code (resend → re-search Gmail).
- No sensitive data (receipt contents, personal details, health data) is ever written to files or the scratchpad — conversation only.
- If the expense is health-related (e.g., a medical receipt): nothing in files or the scratchpad, no medication names in web searches, the consent prompt lists each piece of data shared, and stop if the provider refuses AI.
- Any prepared script or email discloses AI identity ("your AI assistant").

## Troubleshooting

### Session expired

Restart from **Step 2** (login) when errors occur or the page redirects to login; re-search Gmail for a fresh code.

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
