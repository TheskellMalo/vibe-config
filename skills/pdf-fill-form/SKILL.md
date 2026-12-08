---
name: pdf-fill-form
description: Use when the user wants to fill a fillable PDF form — e.g. "/pdf-fill-form [path-or-url]". Detects fields with ../pdf-viewer/scripts/pdf_tools.py fields, maps cryptic field names (Text1, Field_7) to printed labels via rendered pages read with read_file, collects values via ask_user_question, fills with pdf_tools.py fill --set name=value, verifies by rendering; hands signature fields to pdf-sign.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** Vibe Desktop on Windows. Tools: `bash` (PowerShell), `read_file`/`write_file`/`edit` (`read_file` returns images), `run_typescript`, `browser.open` (user's own browser, logins kept), connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls, never uploads a file by itself — the user acts in their own browser; use `ask_user_question` for every consent.

# Fill Form

Help the user complete a fillable PDF form with **visual confirmation** of every value. Real-world PDFs often have machine field names (`Text1`, `Field_7`); the real label ("Date of Birth", "SSN") is printed next to the field on the rendered page — render the page, read the PNG, match each bounding box to its visual label. Corrections: re-run `fill` from the source with new values, or the user edits the field directly in their browser.

## Workflow

1. Detect fields (script path relative to this skill's directory — resolve against the skill base directory; Python gate: `..\pdf-viewer\references\install-python.md`): `python ..\pdf-viewer\scripts\pdf_tools.py fields <pdf>` → JSON `[{name, type, page, rect}]`.
2. If names are cryptic, render the pages that have fields (`... render <pdf> --pages 1,2 --scale 2 --out render\`) and `read_file` each PNG to map rects to printed labels.
3. For each field, infer the value from conversation context or ask via `ask_user_question`, describing the field by its **visual** label ("the 'Date of Birth' box on page 1"). Checkbox/radio values are `true`/`false` or the option string.
4. **Fill** (final step): `python ..\pdf-viewer\scripts\pdf_tools.py fill <pdf> --set f1_1="Jane Doe" --set c1_1=true --out <pdf>.filled.pdf`. Source never overwritten (`--out` defaults to `<name>-out.pdf`, refuses `--out` == input).
5. **Verify:** render each filled page → `read_file` the PNG → the user confirms or asks for edits.
6. Remaining signature field → hand off to the `pdf-sign` skill.

## Style de travail (code mode)

- Chain `fields` + `render` in ONE `bash` command, then read only the rendered PNGs needed; never paste raw field JSON or page dumps into the conversation — summarize compactly, notes in the scratchpad.

## Guardrails

- **Consent + sensitive data:** tax IDs (TIN/SSN), health data (PHI) and any PII are collected via `ask_user_question` in the conversation only — never written to files, batch JSON or the scratchpad, never sent to a third party, no medication names in web searches; if a pharmacy or service refuses AI assistants, stop. Recap exactly which fields and values will be written and get an explicit OK before running `fill`.
- **Duplicates:** check the `--out` path is fresh; `fill` refuses `--out` == input.
- The agent never pays, never calls, never uploads a file by itself — the user acts in their own browser.
