---
name: pdf-viewer
description: Load when the user wants to open, view, annotate, highlight, stamp, fill form fields, or place a signature/initials image on an existing PDF (local file, arXiv paper, or direct PDF URL) and review the result visually. On Windows this skill shows the PDF in the user's own browser (browser.open) and edits it locally with scripts/pdf_tools.py (pypdf/reportlab/pypdfium2, run via bash): text, fields, render-to-PNG, fill, annotate, sign. Not for pure summarization or text extraction — use read_file on the PDF instead. Slash shortcuts: /pdf-open, /pdf-annotate, /pdf-fill-form, /pdf-sign.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** You are running in Vibe Desktop on Windows. Available tools: `bash` (PowerShell / git-bash), `read_file` / `write_file` / `edit` (`read_file` also returns images), `run_typescript`, `browser.open` (opens in the user's own browser, logins kept), the connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls and never uploads a file by itself — the user acts in their own browser (via `browser.open`) while the agent reads the page; use `ask_user_question` for every consent.

# PDF Viewer — Interactive Document Workflows (Vibe edition)

This skill replaces the old local MCP PDF viewer server (no longer shipped
with Vibe) with Vibe-native equivalents. The document is shown in the
**user's own browser**; every edit is computed locally by
`scripts/pdf_tools.py` (run through `bash` with Python 3). The input PDF is
never modified — every operation writes a new `--out` file.

## 0. Prerequisites — Python gate (run once)

```powershell
python --version
```

If Python is missing (or `python` is the Microsoft Store stub), install it
and the libraries exactly as documented in `references/install-python.md`:

```powershell
winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
python -m pip install pypdf reportlab pypdfium2 pillow
python --version
```

Without Python this skill degrades to **view-only** (`browser.open` +
`read_file`): the agent must say it cannot edit the PDF.

Script location: `scripts/pdf_tools.py` relative to this skill's directory
(Vibe reports the skill's base directory when the skill loads). From `bash`,
call it with an absolute path, e.g.
`python "$env:USERPROFILE\.vibe\skills\pdf-viewer\scripts\pdf_tools.py" list --dir .`
The sibling slash skills (`pdf-open`, `pdf-annotate`, `pdf-fill-form`,
`pdf-sign`) call it as `..\pdf-viewer\scripts\pdf_tools.py` relative to their
own skill directory.

## When to use this skill

**Use it when the user wants interactivity:**
- "Show me this contract" / "Open this paper"
- "Highlight the key terms and let me review"
- "Help me fill out this form"
- "Sign this on page 3" / "Add my initials to each page"
- "Stamp this CONFIDENTIAL" / "Mark this as approved"
- "Walk me through this document and annotate the important parts"

**Do NOT use it for pure ingestion:**
- "Summarize this PDF" → use `read_file` directly on the PDF path
- "What does page 5 say?" → use `read_file`
- "Extract the table from section 3" → use `read_file`

The value here is showing the user the document and collaborating on
markup — not streaming text back.

## Vibe tool mapping (replaces the old local viewer server)

| Old viewer action | Vibe equivalent |
|---|---|
| open in the live viewer | `browser.open('file:///C:/.../doc.pdf')` or the HTTPS URL — the user sees the document in their own browser (logins kept); the session "id" is simply the file path |
| list available PDFs | `python pdf_tools.py list --dir <dir>` → JSON `[{"path", "size", "pages"}]` |
| get text (≤ 20 pages) | `read_file` on the PDF, or `python pdf_tools.py text doc.pdf --pages 1-20` |
| screenshot of a page / zoom | `python pdf_tools.py render doc.pdf --pages 1,3-5 --scale 2 --out render\` → PNG per page, then `read_file` the PNG (the image is returned to the model); `--scale 0.5–3.0` = zoom |
| add / update / remove annotations | `python pdf_tools.py annotate doc.pdf --ann batch.json --out doc.annotated.pdf` — one batch = one call (schema: `references/annotations.md`). "Update/remove" = re-run from the **source** PDF with a corrected batch; the tool never edits an output in place and rejects duplicate ids |
| auto-find text and highlight it | `python pdf_tools.py annotate doc.pdf --find-text "termination clause" --type highlight [--page N] [--color #FFFF00]` |
| list form fields + fill them | `python pdf_tools.py fields doc.pdf` → JSON `[{name, type, page, rect}]`; then `python pdf_tools.py fill doc.pdf --set Name=John --set c1_1=true --out doc.filled.pdf` (checkbox/radio: `true`/`false` or the option string) |
| prompt the user for form values upfront | `fields` first, then one grouped `ask_user_question` with the detected fields, then `fill` |
| place a signature/initials image | `python pdf_tools.py sign doc.pdf --image sig.png --page 3 --x 400 --y 700 --width 150 --out doc.signed.pdf` |
| navigate / search | `browser.open` + `read_file`; in-document search via `text` / `--find-text` |
| "download from the viewer toolbar" | `browser.open` the `--out` file and announce its path |

## Annotation types

See `references/annotations.md` — the same 10 types the old server accepted
(highlight, underline, strikethrough, note, freetext, rectangle, circle,
line, stamp, image) with the **same JSON schema**; `annotate --ann` consumes
it unchanged. Coordinates are PDF points (1/72 inch), origin **top-left**,
Y increasing downward; US Letter is 612×792 pt.

## Interactive workflows (adapted)

### Collaborative annotation (AI-driven)

1. Resolve the source (`references/sources.md`): local path in the trusted
   workspace, arXiv `/abs/<id>` → `https://arxiv.org/pdf/<id>`, or a direct
   HTTPS PDF URL.
2. Open visually with `browser.open(...)`; in parallel read the content with
   `read_file` on the PDF or `pdf_tools.py text <pdf> --pages 1-20`.
3. **Propose** a batch of 3–5 annotations in plain language and get an
   explicit OK via `ask_user_question`:
   > "I'll highlight the termination clause on page 2, add a note 'Review
   > 30-day window' next to it, and stamp page 1 as DRAFT. Sound good?"
   (Manual mode: explicit user instructions → apply directly, still verify.)
4. **Apply** — write `batch.json` with `write_file`, then:
   `bash 'python <skill-dir>\scripts\pdf_tools.py annotate doc.pdf --ann batch.json --out doc.annotated.pdf'`
5. **Verify** — `render` the affected page(s) to PNG, `read_file` the PNG,
   show the result, ask for edits.
6. **Iterate** section by section; each batch starts again from the source
   PDF ("undo" = corrected batch from the source).
7. **Finish** — `browser.open(doc.annotated.pdf)` and announce the output
   path.

### Form filling (visual, not just programmatic)

1. `pdf_tools.py fields doc.pdf` → `{name, type, page, rect}` per field.
2. If field names are cryptic (`Text1`, `Field_7`): `render` the pages that
   have fields → `read_file` the PNGs → match each bounding box to its
   printed visual label.
3. Values: infer from conversation context, or ask via `ask_user_question`
   describing the field by its **visual** label ("the 'Date of Birth' box on
   page 1").
4. `pdf_tools.py fill doc.pdf --set f1_1="..." --set c1_1=true --out doc.filled.pdf`
5. `render` each filled page → `read_file` → the user confirms or asks for
   edits (re-run `fill` from the source, or edit directly in the browser).
6. Remaining signature field → hand off to the `pdf-sign` skill.

### Signing (visual, not certified)

1. `ask_user_question` for the signature/initials image path (PNG/JPG) if
   not provided.
2. `pdf_tools.py fields` → signature-type field (page + rect), or ask which
   page/position (top-left origin; bottom-right of US Letter ≈ `x: 400,
   y: 700`).
3. `pdf_tools.py sign doc.pdf --image sig.png --page N --x .. --y .. --width .. [--all-pages] --out doc.signed.pdf`
4. `render` the page → `read_file` → show; adjust by re-running `sign` from
   the source with corrected x/y.
5. **Disclaimer (kept verbatim):** This places your signature **image** on
   the page. It is **not** a certified or cryptographic digital signature.
   For legally binding e-signatures, use a dedicated signing service — in
   the user's browser; the agent never clicks "sign" or "pay".

## Supported sources

See `references/sources.md`: any local path inside the trusted workspace,
arXiv (`/abs/` → `/pdf/<id>`), any direct HTTPS PDF URL (download into the
workspace with `Invoke-WebRequest` if a local copy is needed).

## Out of scope (unchanged)

- **Summarization / text extraction** — use `read_file` instead
- **Certified digital signatures** — image stamping only
- **PDF creation** — this works on existing PDFs only

## Guardrails (mandatory)

- **Consent before action:** recap the exact action (file, annotation batch
  or fields+values, output path) and get an explicit OK via
  `ask_user_question` before writing any output file.
- **Duplicate detection:** before producing an output, check the target
  `--out` path (`Test-Path`) and pick a fresh name; annotation `id`s must be
  unique within a batch (the script rejects duplicates); never overwrite the
  source PDF — `pdf_tools.py` refuses `--out` == input and defaults to
  `<name>-out.pdf`.
- **Budget limits:** annotation batches of 3–5 max; `text` extraction max 20
  pages per call; render only the pages you need.
- **No sensitive data persisted outside the conversation:** never write
  SSN/TIN, health data (PHI), medication names or any PII into files,
  `batch.json` or the scratchpad — values live in the conversation and go
  straight into the PDF output; nothing is sent to any third party; no
  medication names in web searches; if a pharmacy or service refuses AI
  assistants, stop.
- **AI identity disclosure:** any email or message produced on the user's
  behalf must disclose that it comes from "your AI assistant".
- **Golden rule:** the agent never pays, never calls, never uploads a file
  by itself — the user acts in their own browser while the agent reads the
  page.
