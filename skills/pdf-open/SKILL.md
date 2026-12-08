---
name: pdf-open
description: Use when the user wants to open a PDF so they can actually see it — e.g. "/pdf-open [path-or-url]". Opens the PDF visually in the user's own browser (browser.open) and reads its text (read_file / pdf_tools.py text), then offers next steps: annotate (pdf-annotate), fill a form (pdf-fill-form), sign (pdf-sign). Not for pure summarization — use read_file directly on the PDF.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** Vibe Desktop on Windows. Tools: `bash` (PowerShell), `read_file`/`write_file`/`edit` (`read_file` returns images), `run_typescript`, `browser.open` (user's own browser, logins kept), connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls, never uploads a file by itself — the user acts in their own browser; use `ask_user_question` for every consent.

# Open PDF

Display a PDF document in the user's browser — for when the user wants to **see** a document, not just extract its text.

## Instructions

1. The argument is a local path or a URL. If none is given, list candidates (`python ..\pdf-viewer\scripts\pdf_tools.py list --dir <workspace>` or `Get-ChildItem -Recurse *.pdf <workspace>`) and let the user pick via `ask_user_question`. Script path is relative to this skill's directory — resolve against the skill base directory; Python gate: `..\pdf-viewer\references\install-python.md`.
2. Normalize the source (rules in `..\pdf-viewer\references\sources.md`): arXiv `https://arxiv.org/abs/<id>` → `https://arxiv.org/pdf/<id>`; direct HTTPS PDF URL as-is; local file → `file:///C:/...` URL.
3. `browser.open(url)` — the user sees the document in their own browser (logins kept); in parallel read the content with `read_file` on the PDF, or `python ..\pdf-viewer\scripts\pdf_tools.py text <pdf> --pages 1-20`.
4. If fillable fields exist (`python ..\pdf-viewer\scripts\pdf_tools.py fields <pdf>` returns a non-empty JSON list), say so.
5. Offer next steps by document type: contract/report or academic paper → `pdf-annotate`; form → `pdf-fill-form`; signature needed → `pdf-sign`.

## When NOT to use this

If the user only wants a summary or text extraction, do **not** open the browser — use `read_file` on the PDF path instead.

## Style de travail (code mode)

- Run `browser.open` and the `text`/`fields` extraction in parallel (chained `bash` calls or one `run_typescript`); read only the first pages needed (≤ 20 per `text` call) and summarize — no raw page dumps in the conversation.

## Guardrails

- Recap any follow-up action that writes a file and get an explicit OK via `ask_user_question` first.
- Never overwrite the input PDF; outputs go to a fresh `--out` (default `<name>-out.pdf`).
- No sensitive data (SSN/TIN/PHI/PII) in files, batch JSON or the scratchpad — conversation only; nothing is sent to third parties.
- The agent never pays, never calls, never uploads a file by itself — the user acts in their own browser.
