---
name: pdf-sign
description: Use when the user wants to place a signature or initials image on a PDF — e.g. "/pdf-sign [path] [signature-image-path]". Locates the signature field (or a chosen page/position) with ../pdf-viewer/scripts/pdf_tools.py fields, stamps the image with pdf_tools.py sign, and verifies by rendering the page. Image stamp only — NOT a certified or cryptographic e-signature; legal e-signing happens in the user's own browser.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** You are running in Vibe Desktop on Windows. Available tools: `bash` (PowerShell / git-bash), `read_file` / `write_file` / `edit` (`read_file` also returns images), `run_typescript`, `browser.open` (opens in the user's own browser, logins kept), the connectors `connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`, plus `agents.spawn`, `start_session`, `ask_user_question` and `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls and never uploads a file by itself — the user acts in their own browser (via `browser.open`) while the agent reads the page; use `ask_user_question` for every consent.

# Sign PDF

Add a visual signature or initials to a document using an image stamp.

> **Disclaimer:** This places your signature **image** on the page. It is
> **not** a certified or cryptographic digital signature. For legally
> binding e-signatures, use a dedicated signing service.

## Workflow

1. **Get the signature image** — `ask_user_question` for a local PNG/JPG
   path (or HTTPS URL) if it was not given as an argument. If the user has
   none, suggest they create one and save it to a known path in the
   workspace.
2. **Locate the target** (`..\pdf-viewer\scripts\pdf_tools.py` is relative
   to this skill's directory — resolve against the skill base directory;
   Python gate: `..\pdf-viewer\references\install-python.md`):
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py fields <pdf>
   ```
   Look for `type: "signature"` — it gives the page and bounding box.
   Otherwise ask: "Which page, and where on the page?" Coordinate origin is
   top-left, Y down; a typical bottom-right signature on US Letter
   (612×792 pt) is around `x: 400, y: 700`.
3. **Place it** (final step):
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py sign <pdf> --image sig.png --page 3 --x 400 --y 700 --width 150 --out <pdf>.signed.pdf
   ```
   Width/height are auto-detected from the image (aspect ratio preserved)
   when omitted. `--all-pages` stamps initials on every page. The source is
   never overwritten (`--out` defaults to `<name>-out.pdf`; the script
   refuses `--out` == input).
4. **Verify** — render the page and read the PNG (`read_file` returns
   images), show the user:
   ```powershell
   python ..\pdf-viewer\scripts\pdf_tools.py render <pdf>.signed.pdf --page 3 --scale 2 --out render\
   ```
   Adjust the position by re-running `sign` from the source with corrected
   x/y.
5. Pair with `pdf-fill-form` for complete form workflows.

## Guardrails

- **Consent:** recap (file, image, page, coordinates, output path) and get
  an explicit OK via `ask_user_question` before writing any file.
- **Duplicates:** check the `--out` path is fresh; `sign` refuses
  `--out` == input.
- The signature image is sensitive: it stays on the user's machine and goes
  only into the output PDF — never into the scratchpad or a third party.
- For legally binding e-signatures, prepare the PDF and let the **user**
  sign via a dedicated signing service in their own browser
  (`browser.open`); the agent never clicks "sign" or "pay".
