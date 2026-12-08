---
name: financial-statements
description: Generate financial statements (income statement, balance sheet, cash flow) with period-over-period comparison and variance analysis. Use when preparing a monthly or quarterly P&L, closing the books and need to flag material variances, comparing actuals to budget, building a financial summary for leadership review, or looking up GAAP presentation requirements and period-end adjustments.
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files live under `references/` relative to this skill's directory.

# Financial Statements

**Important**: This skill assists with financial statement workflows but does not provide financial advice. All statements should be reviewed by qualified financial professionals before use in reporting or filings.

## Usage

When the user asks for financial statements, confirm the period type and period (they may state them in natural language, e.g. "monthly P&L for 2024-12"):

- `period-type` — `monthly` (vs prior month + prior-year month) · `quarterly` (vs prior quarter + prior-year quarter) · `annual` (vs prior year) · `ytd` (vs prior-year YTD)
- `period` — e.g. `2024-12`, `2024-Q4`, `2024`

## Workflow

1. **Gather data** — pull trial balance / income statement data for the period, comparison periods (prior period, prior year, budget/forecast), and account hierarchy via a configured ERP/data-warehouse connector; if none is configured, ask the user to paste the data or upload a spreadsheet.
2. **Generate income statement** — standard multi-column format (current / prior / variance $ / variance % / budget) — template: `references/statement-formats.md`.
3. **Variance analysis** — per line item: $ variance, % variance, bp change for margins; flag material variances, decompose into drivers, write the narrative — thresholds/decomposition: `references/gaap-variance-adjustments.md`.
4. **Key metrics + material variance summary** — templates: `references/statement-formats.md`.
5. **Output** — formatted statement, metrics, material variance listing with investigation flags, follow-up questions for unexplained variances; offer a drill-down via the `variance-analysis` skill. Balance sheet and cash flow reference formats, GAAP presentation (ASC 220/210/230), and common period-end adjustments/reclassifications: `references/statement-formats.md` and `references/gaap-variance-adjustments.md`.

## Style de travail (code mode)

All arithmetic (variances, margins, bp changes, ratios) runs in ONE `run_typescript` program; return only compact Markdown tables to the context. Large input data (trial balance dumps) goes to the scratchpad and is read back with `read_file` (`offset`/`limit`) — never pasted raw into the conversation.

## References

- `references/statement-formats.md` — income statement, key metrics, material variance, balance sheet, and cash flow templates.
- `references/gaap-variance-adjustments.md` — GAAP presentation (ASC 220/210/230), materiality thresholds, variance decomposition, period-end adjustments and reclassifications.
