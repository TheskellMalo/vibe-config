---
name: pdf-open
description: Use when the user wants to open a PDF so they can actually see it — e.g. "/pdf-open [path-or-url]". Opens the PDF visually in the user's own browser (browser.open) and reads its text (read_file / pdf_tools.py text), then offers next steps: annotate (pdf-annotate), fill a form (pdf-fill-form), sign (pdf-sign). Not for pure summarization — use read_file directly on the PDF.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** You are running in Vibe Desktop on Windows. Available tools: `bash` (PowerShell / git-bash), `read_file` / `write_file` / `edit` (`read_file` also returns images), `run_typescript`, `browser.open` (opens in the user's own browser, logins kept), the connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls and never uploads a file by itself — the user acts in their own browser (via `browser.open`) while the agent reads the page; use `ask_user_question` for every consent.

# Open PDF

Display a PDF document in the user's browser. Use this when the user wants
to **see** a document — not just extract its text.

## Instructions

1. The argument is a local path or a URL. If none is given, list candidates
   and let the user pick via `ask_user_question`:
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py list --dir <workspace>
   ```
   (or `Get-ChildItem -Recurse *.pdf <workspace>`). `..\pdf-viewer\scripts\pdf_tools.py`
   is relative to this skill's directory — resolve it against the skill base
   directory Vibe reports at load time. Python gate:
   `..\pdf-viewer\references\install-python.md`.
2. Normalize the source (rules in `..\pdf-viewer\references\sources.md`):
   arXiv `https://arxiv.org/abs/<id>` → `https://arxiv.org/pdf/<id>`; a
   direct HTTPS PDF URL as-is; a local file → `file:///C:/...` URL.
3. `browser.open(url)` — the user sees the document in their own browser
   (logins kept). In parallel, read the content with `read_file` on the PDF
   path, or `python ..\pdf-viewer\scripts\pdf_tools.py text <pdf> --pages 1-20`.
4. If fillable fields exist
   (`python ..\pdf-viewer\scripts\pdf_tools.py fields <pdf>` returns a
   non-empty JSON list), say so.
5. Offer next steps based on the document type:
   - **Contract / report** → "Want me to highlight key sections or add
     review notes?" → `pdf-annotate`
   - **Form** → "This has fillable fields — shall I help you fill it?" →
     `pdf-fill-form`
   - **Academic paper** → "Shall I walk through and annotate the key
     findings?" → `pdf-annotate`

## When NOT to use this

If the user only wants a summary or text extraction, do **not** open the
browser — use `read_file` on the PDF path instead. This skill is for
interactive, visual workflows.

## Guardrails

- Recap any follow-up action that writes a file and get an explicit OK via
  `ask_user_question` first.
- Never overwrite the input PDF; outputs go to a fresh `--out` (default
  `<name>-out.pdf`).
- No sensitive data (SSN/TIN/PHI/PII) in files, batch JSON or the
  scratchpad — conversation only; nothing is sent to third parties.
- The agent never pays, never calls, never uploads a file by itself — the
  user acts in their own browser.
