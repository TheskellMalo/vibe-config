---
name: pdf-viewer
description: Use when the user wants to open, view, annotate, fill, or sign an existing PDF (local file, arXiv paper, or direct PDF URL) and review the result visually: browser.open in the user's own browser plus local edits via scripts/pdf_tools.py (text, fields, render, fill, annotate, sign). Not for pure summarization — use read_file. Slash shortcuts: /pdf-open, /pdf-annotate, /pdf-fill-form, /pdf-sign.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** Vibe Desktop on Windows. Tools: `bash` (PowerShell), `read_file`/`write_file`/`edit` (`read_file` returns images), `run_typescript`, `browser.open` (user's own browser, logins kept), connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls, never uploads a file by itself — the user acts in their own browser; use `ask_user_question` for every consent.

# PDF Viewer — interactive PDF workflows (Vibe edition)

The document is shown in the **user's own browser** (`browser.open`); every edit is computed locally by `scripts/pdf_tools.py` (run through `bash` with Python 3). The input PDF is never modified — every operation writes a new `--out` file. The sibling slash skills (`pdf-open`, `pdf-annotate`, `pdf-fill-form`, `pdf-sign`) call this toolbox as `..\pdf-viewer\scripts\pdf_tools.py`.

## Prerequisites — Python gate (run once)

`python --version`; if missing or the Microsoft Store stub, install per `references/install-python.md` (winget + `pip install pypdf reportlab pypdfium2 pillow`). Without Python the skill degrades to **view-only** (`browser.open` + `read_file`) — say it cannot edit the PDF. Script location: `scripts/pdf_tools.py` relative to this skill's directory (Vibe reports the base directory at load; from `bash` use an absolute path).

## When to use / not use

- **Use for interactivity:** "show me this contract", "highlight the key terms and let me review", "help me fill this form", "sign this on page 3" / "initials on each page", "stamp this CONFIDENTIAL", "walk me through and annotate the important parts".
- **Do NOT use for pure ingestion:** "summarize this PDF", "what does page 5 say", "extract the table from section 3" → `read_file` on the PDF path.

## Commands (summary)

Full old-viewer → Vibe mapping table: `references/vibe-tool-mapping.md`.

- list PDFs: `python scripts/pdf_tools.py list --dir <dir>` → JSON `[{"path","size","pages"}]`
- text (≤ 20 pages/call): `read_file` on the PDF, or `python scripts/pdf_tools.py text doc.pdf --pages 1-20`
- render pages to PNG: `python scripts/pdf_tools.py render doc.pdf --pages 1,3-5 --scale 2 --out render\` → `read_file` the PNG (image returned to the model)
- annotate: `python scripts/pdf_tools.py annotate doc.pdf --ann batch.json --out doc.annotated.pdf` (schema: `references/annotations.md`, 10 types) or `--find-text "..." --type highlight [--page N] [--color #FFFF00]`
- form fields + fill: `python scripts/pdf_tools.py fields doc.pdf` → `python scripts/pdf_tools.py fill doc.pdf --set Name=John --set c1_1=true --out doc.filled.pdf`
- sign: `python scripts/pdf_tools.py sign doc.pdf --image sig.png --page 3 --x 400 --y 700 --width 150 --out doc.signed.pdf`

## Workflows (detailed)

`references/workflows.md`: collaborative annotation (AI-driven), form filling (visual), signing (visual, not certified). Supported sources: `references/sources.md`. Original pre-migration command docs kept for reference: `references/commands-originals/`.

## Style de travail (code mode)

- Chain independent `pdf_tools.py` calls (`list`/`text`/`fields`/`render`) in ONE `bash` command; run `browser.open` and the text extraction in parallel.
- Read only the needed pages/PNGs (`read_file`; ≤ 20 pages per `text` call); batch JSON and renders stay in files, intermediate notes in the scratchpad — never paste raw dumps into the conversation.

## Guardrails (mandatory)

- **Consent before action:** recap the exact action (file, annotation batch or fields+values, output path) and get an explicit OK via `ask_user_question` before writing any output file.
- **Duplicate detection:** before producing an output, check the target `--out` path (`Test-Path`) and pick a fresh name; annotation `id`s must be unique within a batch (the script rejects duplicates); never overwrite the source PDF — `pdf_tools.py` refuses `--out` == input and defaults to `<name>-out.pdf`.
- **Budget limits:** annotation batches of 3–5 max; `text` extraction max 20 pages per call; render only the pages you need.
- **No sensitive data persisted outside the conversation:** never write SSN/TIN, health data (PHI), medication names or any PII into files, `batch.json` or the scratchpad — values live in the conversation and go straight into the PDF output; nothing is sent to any third party; no medication names in web searches; if a pharmacy or service refuses AI assistants, stop.
- **AI identity disclosure:** any email or message produced on the user's behalf must disclose that it comes from "your AI assistant".
- **Golden rule:** the agent never pays, never calls, never uploads a file by itself — the user acts in their own browser while the agent reads the page.
