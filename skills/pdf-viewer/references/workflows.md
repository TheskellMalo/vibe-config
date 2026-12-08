# Interactive workflows — pdf-viewer (detail)

Detail of the section moved out of `SKILL.md`. The sibling slash skills (`pdf-open`, `pdf-annotate`, `pdf-fill-form`, `pdf-sign`) implement the same workflows step by step.

Annotation types and JSON schema: `annotations.md` — the same 10 types the old server accepted (highlight, underline, strikethrough, note, freetext, rectangle, circle, line, stamp, image) with the **same JSON schema**; `annotate --ann` consumes it unchanged. Coordinates are PDF points (1/72 inch), origin **top-left**, Y increasing downward; US Letter is 612×792 pt.

## Collaborative annotation (AI-driven)

1. Resolve the source (`sources.md`): local path in the trusted workspace, arXiv `/abs/<id>` → `https://arxiv.org/pdf/<id>`, or a direct HTTPS PDF URL.

2. Open visually with `browser.open(...)`; in parallel read the content with `read_file` on the PDF or `pdf_tools.py text <pdf> --pages 1-20`.

3. **Propose** a batch of 3–5 annotations in plain language and get an explicit OK via `ask_user_question`:

   > "I'll highlight the termination clause on page 2, add a note 'Review 30-day window' next to it, and stamp page 1 as DRAFT. Sound good?"

   (Manual mode: explicit user instructions → apply directly, still verify.)

4. **Apply** — write `batch.json` with `write_file`, then:
   `bash 'python <skill-dir>\scripts\pdf_tools.py annotate doc.pdf --ann batch.json --out doc.annotated.pdf'`

5. **Verify** — `render` the affected page(s) to PNG, `read_file` the PNG, show the result, ask for edits.

6. **Iterate** section by section; each batch starts again from the source PDF ("undo" = corrected batch from the source).

7. **Finish** — `browser.open(doc.annotated.pdf)` and announce the output path.

## Form filling (visual, not just programmatic)

1. `pdf_tools.py fields doc.pdf` → `{name, type, page, rect}` per field.

2. If field names are cryptic (`Text1`, `Field_7`): `render` the pages that have fields → `read_file` the PNGs → match each bounding box to its printed visual label.

3. Values: infer from conversation context, or ask via `ask_user_question` describing the field by its **visual** label ("the 'Date of Birth' box on page 1").

4. `pdf_tools.py fill doc.pdf --set f1_1="..." --set c1_1=true --out doc.filled.pdf`

5. `render` each filled page → `read_file` → the user confirms or asks for edits (re-run `fill` from the source, or edit directly in the browser).

6. Remaining signature field → hand off to the `pdf-sign` skill.

## Signing (visual, not certified)

1. `ask_user_question` for the signature/initials image path (PNG/JPG) if not provided.

2. `pdf_tools.py fields` → signature-type field (page + rect), or ask which page/position (top-left origin; bottom-right of US Letter ≈ `x: 400, y: 700`).

3. `pdf_tools.py sign doc.pdf --image sig.png --page N --x .. --y .. --width .. [--all-pages] --out doc.signed.pdf`

4. `render` the page → `read_file` → show; adjust by re-running `sign` from the source with corrected x/y.

5. **Disclaimer (kept verbatim):** This places your signature **image** on the page. It is **not** a certified or cryptographic digital signature. For legally binding e-signatures, use a dedicated signing service — in the user's browser; the agent never clicks "sign" or "pay".

## Supported sources

See `sources.md`: any local path inside the trusted workspace, arXiv (`/abs/` → `/pdf/<id>`), any direct HTTPS PDF URL (download into the workspace with `Invoke-WebRequest` if a local copy is needed).

## Out of scope (unchanged)

- **Summarization / text extraction** — use `read_file` instead
- **Certified digital signatures** — image stamping only
- **PDF creation** — this works on existing PDFs only
