---
name: journal-entry-prep
description: Prepare journal entries with proper debits, credits, and supporting documentation for month-end close. Use when booking accruals, prepaid amortization, fixed asset depreciation, payroll entries, revenue recognition, or any manual journal entry.
user-invocable: false
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files live in this skill's directory (`references/`), referenced by paths relative to it.

# Journal Entry Preparation

**Important**: This skill assists with journal entry workflows but does not provide financial advice. All entries should be reviewed by qualified financial professionals before posting.

Best practices, standard entry types, documentation requirements, and review workflows for journal entry preparation.

## Workflow

1. **Pick the entry type** (details + typical debit/credit legs + calculation sources: `references/entry-types.md`): AP accrual, fixed-asset depreciation, prepaid amortization, payroll accrual, or revenue recognition (ASC 606 five steps).
2. **Gather source data** (PO receipts, contracts, FA register, amortization schedules, payroll register, GL/TB) — via a configured connector in ONE `run_typescript` program, or ask the user to paste/p provide a spreadsheet.
3. **Attach the required documentation**: memo, calculation support, source document references, period, preparer, approval per the authorization matrix, reversal indicator (full list: `references/entry-types.md`).
4. **Review before posting**: balanced entry, right period/accounts/coding, auto-reversal set, no duplicates, within authority — full checklist + approval matrix + 12 common errors: `references/review-and-errors.md`.
5. **Output**: formatted entry (lines with account code/name/debit/credit/department/memo + balanced totals), supporting calculations, prior-period comparison, flagged items, posting instructions.

## Style de travail (code mode)

- Do all calculations in ONE `run_typescript` program (or a script via `bash`); return only the balanced entry + totals — never raw TB/subledger dumps in the conversation.
- Voluminous data → files, read back with `read_file` offset/limit or grep; intermediate notes in the scratchpad.
