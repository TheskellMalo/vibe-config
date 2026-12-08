---
name: pdf-annotate
description: Use when the user wants to collaboratively annotate a PDF — highlight, underline, strikethrough, notes, freetext, shapes, stamps or images — e.g. "/pdf-annotate [path-or-url]". Walks the document section by section, proposes batches of 3-5 annotations approved via ask_user_question, applies them with ../pdf-viewer/scripts/pdf_tools.py annotate (JSON schema in ../pdf-viewer/references/annotations.md), and verifies each batch by rendering pages to PNG and reading them with read_file.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** You are running in Vibe Desktop on Windows. Available tools: `bash` (PowerShell / git-bash), `read_file` / `write_file` / `edit` (`read_file` also returns images), `run_typescript`, `browser.open` (opens in the user's own browser, logins kept), the connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls and never uploads a file by itself — the user acts in their own browser (via `browser.open`) while the agent reads the page; use `ask_user_question` for every consent.

# Annotate PDF

Walk through a document with the user, proposing and applying annotations
section by section. Each batch is approved before it is written, and each
result is verified visually before continuing.

## Workflow (AI-driven default)

1. **Open** — `browser.open` the PDF (`file:///C:/...` or HTTPS URL) so the
   user can see it; read the content with `read_file` on the PDF or
   `python ..\pdf-viewer\scripts\pdf_tools.py text <pdf> --pages 1-20`
   (≤ 20 pages per block). (`..\pdf-viewer\scripts\pdf_tools.py` is relative
   to this skill's directory — resolve against the skill base directory.
   Python gate: `..\pdf-viewer\references\install-python.md`.)
2. **Propose** — describe the batch in plain language and get the OK with
   `ask_user_question`:
   > "I'll highlight the termination clause on page 2, add a note 'Review
   > 30-day window' next to it, and stamp page 1 as DRAFT. Sound good?"
3. **Apply** — write the batch to `batch.json` with `write_file` (schema:
   `..\pdf-viewer\references\annotations.md` — 10 types: highlight,
   underline, strikethrough, note, freetext, rectangle, circle, line,
   stamp, image), then run from `bash`:

   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py annotate <pdf> --ann batch.json --out <pdf>.annotated.pdf
   ```

   The source PDF is never overwritten — `--out` defaults to
   `<name>-out.pdf`, and the script refuses `--out` == input.
4. **Review** — render the affected page(s) to PNG and read the image
   (`read_file` returns images), show the result, ask for edits:
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py render <pdf>.annotated.pdf --pages 2 --scale 2 --out render\
   ```
5. **Iterate** — next section, repeat. "Undo" = re-run `annotate` from the
   source PDF with a corrected batch.
6. **Finish** — `browser.open` the output PDF and announce its path.

## Manual mode

If the user gives explicit instructions ("highlight paragraph 3", "stamp
CONFIDENTIAL on every page"), skip the proposal step and apply directly —
still verify with a render.

## Tips

- Prefer auto-find over manual `rects` for text:
  ```powershell
  python ..\pdf-viewer\scripts\pdf_tools.py annotate <pdf> --find-text "termination clause" --type highlight --out out.pdf
  ```
- Batch related annotations in one `annotate` call; keep batches small
  (3–5 annotations) so review is easy.

## Guardrails

- **Consent:** recap the batch (ids, pages, output path) and get an explicit
  OK via `ask_user_question` before writing any file.
- **Duplicates:** the script rejects duplicate annotation ids in a batch;
  check the target `--out` path (`Test-Path`) and pick a fresh name.
- **Budget:** 3–5 annotations per batch; ≤ 20 pages per `text` call; render
  only the pages you need.
- **No sensitive data** (SSN/TIN/PHI/PII) in files, `batch.json` or the
  scratchpad — conversation only; nothing to third parties.
- The agent never pays, never calls, never uploads a file by itself — the
  user acts in their own browser.
