---
name: xlsx
description: "Use when a spreadsheet file (.xlsx/.xlsm/.xltx/.csv/.tsv) is the primary input or output: open, read, edit, fix, create, convert, clean messy tabular data, add formulas/formatting/charts. Trigger when the user names a spreadsheet by path or casually (\"the xlsx in my downloads\"). Deliverable must be a spreadsheet — not a Word doc, HTML report, script, DB pipeline, or Sheets API."
license: Complete terms in LICENSE.txt
---

> **Vibe note:** run all commands through the `bash` tool (PowerShell on Windows; `python …` / `pip install …` via it). Support scripts live under `scripts/` relative to this skill's directory — from `bash`, `cd` into it first or use absolute paths. Detailed gotchas and templates are in `references/` — read them only when needed.

# XLSX creation, editing, and analysis

| Task | Approach |
|---|---|
| **Create** or **edit** with formulas/formatting | `openpyxl` — gotchas : `references/openpyxl-gotchas.md` |
| **Bulk data** in or out | `pandas` (`read_excel`, `to_excel`) |
| **Quick look** at a sheet | `markitdown file.xlsx` — `## SheetName` per sheet; reads `.xlsm` too. No cell coordinates, so don't plan edits from it |
| **Read** a model (formulas *and* values) | two `load_workbook` passes — see `references/openpyxl-gotchas.md` |

> Write the script and import `openpyxl`/`pandas`/`markitdown` directly. Only if an import fails (or the `markitdown` command is missing): `pip install` the missing package via the `bash` tool.

## Style de travail (code mode)

- Do ALL spreadsheet work in ONE python program run via `bash`/`run_typescript` (load workbook, transform, save, then `python scripts/recalc.py`); return only the compact JSON summary (`status`, `total_errors`, error cells) — never paste cell dumps or the recalc log into the conversation.
- Read big sheets by streaming/aggregating in the sandbox (pandas), not by dumping ranges; grep the sheet XML (`xl/worksheets/…`) with `Select-String` when hunting a specific cell, then `read_file` just that range.
- Keep the working script in the scratchpad or workspace, not in the chat.

## Requirements for every output

- **Professional font** (Arial, Times New Roman) throughout, unless the user says otherwise.
- **Zero formula errors.** Never ship while `recalc.py` reports `errors_found`; the one exception is under `not_computed` (voir `references/recalc.md`). If you think an error predates you, prove it: load the *original* with `data_only=True` and look at that cell. An error you introduced looks exactly like one you inherited.
- **Use formulas, never hardcoded results.** Write `sheet['B10'] = '=SUM(B2:B9)'`, not the Python-computed total. The sheet must recalculate when its inputs change.
- **Follow the user's spec literally.** Exact tab names, exact column headers, and the formula they spelled out. A redesign that computes something else fails, however elegant.
- **Document every assumption and hardcoded number** where the reader will see it — a cell comment, or an adjacent cell at a table's end. Cite a real source when one exists (`Source: Company 10-K, FY2024, Page 45, Revenue Note, [SEC EDGAR URL]`); when the number came from the user, say so plainly.
- **A workbook *you create* for someone to fill in** needs a short legend naming which cells to edit, and one example row of realistic values showing the expected format. Never add such a row to a file you were asked to edit.
- **Editing an existing file: match its conventions exactly.** They override every guideline here. Find its designated input cells first — a distinct font color, fill, or shading marks them — write only there, and leave every existing formula untouched.

## Recalculate (mandatory whenever the file contains formulas)

```bash
python scripts/recalc.py output.xlsx [timeout_seconds]   # default 30
```

Returns JSON `status` (`success` | `errors_found`), `total_formulas`, `total_errors`, `error_summary`. Fix what it names and run again. `error` key instead of `status` = nothing recalculated (exits non-zero); `errors_found` exits 0, so never treat a clean exit as a clean workbook. Full semantics (`not_computed`, `<v>` deletion, stale values) : `references/recalc.md`.

## Choosing formulas that survive verification

Prefer Excel-2007-era functions (`SUMIFS`, `INDEX`, `MATCH`, `IFERROR`, `SUMPRODUCT`); six post-2007 functions need an `_xlfn.` prefix; never `XLOOKUP`/`XMATCH`/`SORT`/`FILTER`/`UNIQUE`/`SEQUENCE`. Détails : `references/formulas.md`.

## Financial models

Color/number/structure conventions for models (blue inputs, black formulas, green intra-sheet links, red cross-file links, yellow assumptions; `$#,##0`, `0.0%` as fractions, `0.0x` multiples). Détails : `references/financial-models.md`.

## Dependencies

`openpyxl`, `pandas`, `markitdown` (pip via the `bash` tool — install only if an import fails or the command is missing) · LibreOffice (`soffice`, via `scripts/office/soffice.py`)
