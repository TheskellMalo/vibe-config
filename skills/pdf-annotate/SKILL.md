---
name: pdf-annotate
description: Use when the user wants to collaboratively annotate a PDF — highlight, underline, strikethrough, notes, freetext, shapes, stamps or images — e.g. "/pdf-annotate [path-or-url]". Proposes batches of 3-5 annotations approved via ask_user_question, applies them with ../pdf-viewer/scripts/pdf_tools.py annotate, verifies each batch by rendering pages to PNG read with read_file.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** Vibe Desktop on Windows. Tools: `bash` (PowerShell), `read_file`/`write_file`/`edit` (`read_file` returns images), `run_typescript`, `browser.open` (user's own browser, logins kept), connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls, never uploads a file by itself — the user acts in their own browser; use `ask_user_question` for every consent.

# Annotate PDF

Walk through a document with the user, proposing and applying annotations section by section. Each batch is approved before it is written, and each result is verified visually before continuing.

## Workflow (AI-driven default)

1. **Open** — `browser.open` the PDF (`file:///C:/...` or HTTPS URL); read content with `read_file` or `python ..\pdf-viewer\scripts\pdf_tools.py text <pdf> --pages 1-20` (≤ 20 pages per block). The script path is relative to this skill's directory — resolve against the skill base directory; Python gate: `..\pdf-viewer\references\install-python.md`.
2. **Propose** — describe the batch in plain language ("highlight the termination clause on page 2, add a note 'Review 30-day window', stamp page 1 as DRAFT") and get the OK via `ask_user_question`.
3. **Apply** — write `batch.json` with `write_file` (schema: `..\pdf-viewer\references\annotations.md` — 10 types), then from `bash`: `python ..\pdf-viewer\scripts\pdf_tools.py annotate <pdf> --ann batch.json --out <pdf>.annotated.pdf`. The source PDF is never overwritten — `--out` defaults to `<name>-out.pdf` and refuses `--out` == input.
4. **Review** — render the affected page(s) to PNG (`python ..\pdf-viewer\scripts\pdf_tools.py render <pdf>.annotated.pdf --pages 2 --scale 2 --out render\`) and read the image with `read_file`; show the result, ask for edits.
5. **Iterate** — next section, repeat. "Undo" = re-run `annotate` from the source PDF with a corrected batch.
6. **Finish** — `browser.open` the output PDF and announce its path.

Manual mode: explicit user instructions ("highlight paragraph 3", "stamp CONFIDENTIAL on every page") → skip the proposal step and apply directly, still verify with a render. Prefer `--find-text "..." --type highlight` over manual `rects` for text; batch related annotations in one call, 3–5 per batch so review stays easy.

## Style de travail (code mode)

- Chain independent `pdf_tools.py` calls (`text`, `fields`, `render`) in ONE `bash` command; run `browser.open` and the text extraction in parallel.
- Render only the pages you need and read the PNGs with `read_file`; keep `batch.json` as a file — never paste raw dumps into the conversation; intermediate notes go to the scratchpad.

## Guardrails

- **Consent:** recap the batch (ids, pages, output path) and get an explicit OK via `ask_user_question` before writing any file.
- **Duplicates:** the script rejects duplicate annotation ids in a batch; check the target `--out` path (`Test-Path`) and pick a fresh name.
- **Budget:** 3–5 annotations per batch; ≤ 20 pages per `text` call; render only the pages you need.
- **No sensitive data** (SSN/TIN/PHI/PII) in files, `batch.json` or the scratchpad — conversation only; nothing to third parties.
- The agent never pays, never calls, never uploads a file by itself — the user acts in their own browser.
