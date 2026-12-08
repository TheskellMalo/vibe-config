---
name: pdf-fill-form
description: Use when the user wants to fill a fillable PDF form — e.g. "/pdf-fill-form [path-or-url]". Detects fields with ../pdf-viewer/scripts/pdf_tools.py fields, maps cryptic field names (Text1, Field_7) to their printed labels via rendered pages read with read_file, collects values via ask_user_question, fills with pdf_tools.py fill --set name=value, and verifies by rendering. Hands remaining signature fields to the pdf-sign skill.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** You are running in Vibe Desktop on Windows. Available tools: `bash` (PowerShell / git-bash), `read_file` / `write_file` / `edit` (`read_file` also returns images), `run_typescript`, `browser.open` (opens in the user's own browser, logins kept), the connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls and never uploads a file by itself — the user acts in their own browser (via `browser.open`) while the agent reads the page; use `ask_user_question` for every consent.

# Fill Form

Help the user complete a fillable PDF form. Unlike pure programmatic
filling, the user gets **visual confirmation** of every value and can ask
for corrections.

## Why this approach

- **Visual confirmation** — render each filled page to PNG and read it with
  `read_file` (images are returned to the model) so the user sees each value
  land in the right box.
- **Unnamed / unlabeled fields** — many real-world PDFs have machine names
  like `Text1`, `Field_7`, or no name at all; the real label ("Date of
  Birth", "SSN") is printed **next to** the field on the rendered page, not
  in the field metadata. Render the page, read the PNG, and match each
  bounding box to its visual label.
- **Easy correction** — re-run `fill` from the source with new values, or
  the user edits the field directly in their browser (`browser.open` the
  PDF).

## Workflow

1. Detect the fields (`..\pdf-viewer\scripts\pdf_tools.py` is relative to
   this skill's directory — resolve against the skill base directory;
   Python gate: `..\pdf-viewer\references\install-python.md`):
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py fields <pdf>
   ```
   → JSON list of `{name, type, page, rect}`.
2. If the names are cryptic, render the pages that have fields and read the
   PNGs to map each rect to its printed label:
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py render <pdf> --pages 1,2 --scale 2 --out render\
   # then read_file each render\<pdf>_p<N>.png
   ```
3. For each field, infer the value from conversation context (name, date,
   email) or ask via `ask_user_question`, describing the field by its
   **visual** label ("the 'Date of Birth' box on page 1"). Checkbox/radio
   values are `true`/`false` or the option string.
4. **Fill** (final step):
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py fill <pdf> --set f1_1="Jane Doe" --set c1_1=true --out <pdf>.filled.pdf
   ```
   The source is never overwritten (`--out` defaults to `<name>-out.pdf`,
   and the script refuses `--out` == input).
5. **Verify:** render each filled page → `read_file` the PNG → the user
   confirms or asks for edits.
6. Remaining signature field → hand off to the `pdf-sign` skill.

## Guardrails

- **Consent + sensitive data:** tax IDs (TIN/SSN), health data (PHI) and any
  PII are collected via `ask_user_question` in the conversation only — never
  written to files, batch JSON or the scratchpad, never sent to a third
  party, no medication names in web searches; if a pharmacy or service
  refuses AI assistants, stop. Recap exactly which fields and values will be
  written and get an explicit OK before running `fill`.
- **Duplicates:** check the `--out` path is fresh; `fill` refuses
  `--out` == input.
- The agent never pays, never calls, never uploads a file by itself — the
  user acts in their own browser.
