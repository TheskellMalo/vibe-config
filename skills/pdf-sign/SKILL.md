---
name: pdf-sign
description: Use when the user wants to place a signature or initials image on a PDF — e.g. "/pdf-sign [path] [signature-image-path]". Locates the signature field with ../pdf-viewer/scripts/pdf_tools.py fields, stamps the image with pdf_tools.py sign, verifies by rendering. Image stamp only — NOT a certified or cryptographic e-signature; legal e-signing happens in the user's own browser.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** Vibe Desktop on Windows. Tools: `bash` (PowerShell), `read_file`/`write_file`/`edit` (`read_file` returns images), `run_typescript`, `browser.open` (user's own browser, logins kept), connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls, never uploads a file by itself — the user acts in their own browser; use `ask_user_question` for every consent.

# Sign PDF

Add a visual signature or initials to a document using an image stamp.

> **Disclaimer:** This places your signature **image** on the page. It is **not** a certified or cryptographic digital signature. For legally binding e-signatures, use a dedicated signing service in the user's own browser.

## Workflow

1. **Get the signature image** — `ask_user_question` for a local PNG/JPG path (or HTTPS URL) if not given as an argument; if the user has none, suggest creating one and saving it in the workspace.
2. **Locate the target** (script path relative to this skill's directory — resolve against the skill base directory; Python gate: `..\pdf-viewer\references\install-python.md`): `python ..\pdf-viewer\scripts\pdf_tools.py fields <pdf>` — look for `type: "signature"` (page + bounding box). Otherwise ask which page/position; origin is top-left, Y down, US Letter 612×792 pt → bottom-right ≈ `x: 400, y: 700`.
3. **Place it** (final step): `python ..\pdf-viewer\scripts\pdf_tools.py sign <pdf> --image sig.png --page 3 --x 400 --y 700 --width 150 --out <pdf>.signed.pdf`. Width/height auto-detected (aspect preserved) when omitted; `--all-pages` stamps initials on every page. Source never overwritten (`--out` defaults to `<name>-out.pdf`, refuses `--out` == input).
4. **Verify** — render the page (`... render <pdf>.signed.pdf --page 3 --scale 2 --out render\`) and read the PNG with `read_file`; adjust by re-running `sign` from the source with corrected x/y.
5. Pair with `pdf-fill-form` for complete form workflows.

## Style de travail (code mode)

- Chain `fields` + `render` in ONE `bash` command and read only the affected PNG; never paste raw field JSON or renders into the conversation.

## Guardrails

- **Consent:** recap (file, image, page, coordinates, output path) and get an explicit OK via `ask_user_question` before writing any file.
- **Duplicates:** check the `--out` path is fresh; `sign` refuses `--out` == input.
- The signature image is sensitive: it stays on the user's machine and goes only into the output PDF — never into the scratchpad or a third party.
- For legally binding e-signatures, prepare the PDF and let the **user** sign via a dedicated signing service in their own browser (`browser.open`); the agent never clicks "sign" or "pay".
