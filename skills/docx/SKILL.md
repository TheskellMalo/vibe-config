---
name: docx
description: "Use for Word tasks: create, read, edit, or convert .docx/.dotx — tracked changes, comments, find-and-replace, images, templates, or any Word deliverable (download, email, print). Vibe has no Docs connector: produce the file with this skill. Triggers: 'Word doc', '.docx', '.dotx', 'tracked changes', 'Word deliverable'. Not for PDFs, spreadsheets, or Google Docs."
license: Complete terms in LICENSE.txt
---

> **Vibe note:** run all commands through the `bash` tool (PowerShell on Windows; git-bash is available for .sh-style commands). Read/write files with `read_file`/`write_file`/`edit`, run sandboxed code with `run_typescript`, open previews with the `browser` plugin. Support scripts live under `scripts/` and references under `references/`, relative to this skill's directory — from `bash`, `cd` into it first or use absolute paths.

# DOCX creation, editing, and analysis

Vibe has no built-in Docs feature or document connector: whenever the user names Word/.docx/.dotx, asks for tracked changes, or supplies a .docx/.dotx file to change or use as a template, make the document with this skill. A `.docx` is a ZIP archive of XML files. Choose the approach by task:

| Task | Approach |
|---|---|
| **Create** a new document | `docx` (npm) script run with `node` via `bash` — gotchas: `references/docx-js-gotchas.md` |
| **Edit** an existing document | unpack → `scripts/merge_runs.py` → edit `word/document.xml` in place → rezip → `scripts/office/validate.py` — full commands + tracked-changes/comments details: `references/editing-commands.md` |
| **Read** content | `pandoc -t markdown file.docx` (install pandoc via `winget install pandoc` if missing; or extract text with python-docx) |
| **Verify** the output | render to PDF/PNG and read the images with `read_file` — commands: `references/verify-output.md` |

## Fitting a page limit

When a document runs over the page limit the user asked for, cut words. Don't shrink the type, narrow the margins or tighten the spacing to fit — that makes the page harder to read. Keep body text at 11–12 pt and margins at 0.75–1 in, or at the size and margins the user's own file already uses. Cut filler and repetition before facts, and cut no more than the limit needs. Safety warnings, doses, limits, fees and contract terms are an exception: keep their full meaning, with every condition attached, because readers act on them and a dropped condition can cause harm or cost money. If a document can't fit without dropping or weakening one of these items, make the margins, spacing or type slightly smaller (body text no smaller than 10 pt) or let the document run over, and tell the user which change you made and why. Then compare your version with the original and list every fact, name, number or point you removed; don't say everything was kept unless it was. If the user asks for or allows smaller type, narrower margins or tighter spacing, or says not to cut any text, do what they said.

## Style de travail (code mode)

- Batch the independent file operations (unpack, `merge_runs.py`, validate several outputs, text extraction) in ONE `run_typescript` program with `Promise.allSettled`; keep only compact results in the context.
- Never paste raw `document.xml` into the conversation: use `grep` / `read_file` with `offset`/`limit` on unpacked files; drop intermediates in the scratchpad.
- Dependent steps (unpack → edit → rezip → validate) stay sequential in `bash`.

## Dependencies

`docx` (npm — `npm install docx` via the `bash` tool if `require('docx')` fails) · `pandoc` (`winget install pandoc` if missing) · LibreOffice (`soffice`, via `scripts/office/soffice.py`) · `pdftoppm` (Poppler — `choco install poppler` if missing, else render pages with pypdfium2, see the pdf skill)

## References

- `references/docx-js-gotchas.md` — docx-js footguns (page size, tables, shading, lists, images, headings, TOC).
- `references/editing-commands.md` — unpack/edit/rezip/validate commands, tracked changes, comments.
- `references/verify-output.md` — render-and-inspect commands for a finished .docx.
