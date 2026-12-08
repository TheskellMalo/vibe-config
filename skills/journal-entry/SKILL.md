---
name: journal-entry
description: Prepare journal entries with proper debits, credits, and supporting detail. Use when booking month-end accruals (AP, payroll, prepaid), recording depreciation or amortization, posting revenue recognition or deferred revenue adjustments, or documenting an entry for audit review.
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. This skill has no support files — everything is in this `SKILL.md`.

# Journal Entry Preparation

**Important**: This skill assists with journal entry workflows but does not provide financial advice. All entries should be reviewed by qualified financial professionals before posting.

## Usage

When the user asks to prepare a journal entry, confirm the entry type and period (they may state them in natural language, e.g. "AP accrual for 2024-12"):

- `type` — one of: `ap-accrual` (goods/services received, not invoiced), `fixed-assets` (depreciation/amortization), `prepaid` (amortization of insurance, software, rent…), `payroll` (salaries, benefits, taxes, bonus accruals), `revenue` (recognition + deferred revenue adjustments)
- `period` — the accounting period (e.g., `2024-12`, `2024-Q4`, `2024`)

## Workflow

1. **Gather source data**: if an ERP/data warehouse is reachable through a connector configured in Vibe (e.g. an MCP server), pull the trial balance for the period, subledger detail for the relevant accounts, prior-period entries of the same type, and current GL balances — all in ONE `run_typescript` program. If no data source is configured, ask the user to paste trial balance / GL data or provide a spreadsheet.
2. **Calculate the entry** by type (debit/credit legs):
   - **AP accrual**: goods/services received but not invoiced → Debit expense (or capitalize) / Credit accrued liabilities
   - **Fixed assets**: period depreciation by class and method (straight-line, declining balance, units of production) → Debit depreciation expense / Credit accumulated depreciation
   - **Prepaid**: period amortization per item → Debit expense by type / Credit prepaid expense
   - **Payroll**: accrued salaries, benefits, employer taxes, bonus → Debit salary/benefits/tax expense / Credit accrued payroll, benefits, taxes
   - **Revenue**: performance obligations review, deferred revenue adjustment → Debit deferred revenue (or AR) / Credit revenue by stream
3. **Generate the entry** in standard format:

```
Journal Entry: [Type] — [Period]
Prepared by: [User]   Date: [Period end date]

| Line | Account Code | Account Name | Debit | Credit | Department | Memo |
|------|-------------|--------------|-------|--------|------------|------|
| 1    | XXXX        | [Name]       | X,XXX |        | [Dept]     | [Detail] |
| 2    | XXXX        | [Name]       |       | X,XXX  | [Dept]     | [Detail] |
|      |             | **Total**    | X,XXX | X,XXX  |            |      |

Supporting Detail: [calculation basis and assumptions] [reference to schedule/doc]
Reversal: [Yes/No — if yes, reversal date]
```

4. **Review checklist** before finalizing: debits = credits; correct period; valid account codes; amounts supported by calculations; clear memo for audit; correct department/cost center; consistent with prior period; reversal flag set (accruals auto-reverse); documentation referenced; within approval authority; no unusual out-of-pattern amounts.
5. **Output**: the formatted entry, supporting calculations, comparison to prior period (if available), flagged follow-ups, and posting instructions (manual entry or ERP upload format).

## Style de travail (code mode)

- Do all calculations in ONE `run_typescript` program (or a script run via `bash`); return only the balanced entry + totals to the conversation — never raw trial-balance dumps.
- Voluminous source data (TB, subledgers) → files, read back with `read_file` offset/limit or grep; intermediate notes in the scratchpad.
