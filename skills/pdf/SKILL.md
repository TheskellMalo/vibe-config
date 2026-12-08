---
name: pdf
description: Use for anything with PDFs: read/extract text/tables, merge, split, rotate, watermark, create, fill forms, encrypt/decrypt, extract images, OCR scanned PDFs. Trigger on any mention of a .pdf file or a request to produce one.
license: Complete terms in LICENSE.txt
---

> **Vibe note:** run all commands through the `bash` tool (PowerShell on Windows; Python via `python …` and `pip install …` through it). Read/write files with `read_file`/`write_file`/`edit`, inspect rendered pages with `read_file` (it returns images), open a PDF visually with the `browser` plugin. Support files live in this skill's directory, referenced by paths relative to it: `REFERENCE.md` (advanced), `FORMS.md` (form filling), `references/code-examples.md` (copy-paste code), `scripts/` (helpers). Vibe reports the skill's base directory when it loads; from `bash`, `cd` into it first.

# PDF Processing Guide

## Workflow

1. **Pick the tool** (table below); install deps via `bash` (`pip install pypdf pdfplumber pypdfium2 reportlab pytesseract pdf2image …`). Optional CLI tools on Windows: `choco install poppler`, `winget install qpdf`, `winget install pdftk` — or skip them, the Python equivalents need no external binaries. Copy-paste examples per library/CLI: `references/code-examples.md`.
2. **Write the processing code** to a script in the workspace (`write_file`), run it with `bash` (`python script.py …`). For many/large PDFs, process everything in one script and write results to files.
3. **Verify**: render pages to PNG (`scripts/convert_pdf_to_images.py` or pypdfium2 per `REFERENCE.md`) and read them with `read_file` (returns the image); or extract text and grep it.
4. **Route by task**: fill a form → `FORMS.md` (order matters: `scripts/check_fillable_fields.py` first). Advanced features (pypdfium2 rendering, pdf-lib JS, troubleshooting) → `REFERENCE.md`.

## Quick Reference

| Task | Best Tool | Command/Code |
|------|-----------|--------------|
| Merge PDFs | pypdf | `writer.add_page(page)` |
| Split PDFs | pypdf | One page per file |
| Extract text | pdfplumber | `page.extract_text()` |
| Extract tables | pdfplumber | `page.extract_tables()` |
| Create PDFs | reportlab | Canvas or Platypus |
| Command line merge | qpdf | `qpdf --empty --pages ...` |
| OCR scanned PDFs | pytesseract | Convert to image first |
| Fill PDF forms | pypdf scripts (see FORMS.md) | See FORMS.md |

## Helper scripts (`scripts/`)

`check_fillable_fields.py`, `extract_form_field_info.py`, `extract_form_structure.py`, `fill_fillable_fields.py`, `fill_pdf_form_with_annotations.py`, `convert_pdf_to_images.py`, `create_validation_image.py`, `check_bounding_boxes.py` — usage in `FORMS.md`.

## Style de travail (code mode)

- Do all PDF processing inside scripts run via `bash` (or orchestrate connector/file calls in ONE `run_typescript` program); aggregate and filter inside the script and return only the compact result (page counts, field lists, totals) to the conversation.
- Extracted text, rendered pages, big tables → files, read back with `read_file` offset/limit or grep; intermediate notes in the scratchpad — never paste raw dumps in chat.

## Guardrails

- **Never use Unicode sub/superscript characters (₀₁₂…, ⁰…) in ReportLab PDFs** — built-in fonts lack those glyphs and render black boxes. Use `<sub>`/`<super>` tags in Paragraphs, or manual font-size/position for canvas text (example: `references/code-examples.md`).
- Never overwrite the user's original PDF — write outputs under new names.
