# Annotation JSON schema (consumed by `pdf_tools.py annotate --ann`)

This is the schema of the original local PDF viewer server, **reused
unchanged**. A batch file is either a bare JSON array or
`{"annotations": [ ... ]}`.

All annotations require:

- `id` — unique string within the batch (duplicates are rejected by the
  script)
- `type` — one of the 10 types below
- `page` — 1-indexed page number

Coordinates are PDF points (1/72 inch), origin **top-left**, Y increases
downward. US Letter is 612×792 pt. (`pdf_tools.py` converts to PDF user
space internally.)

| Type | Key properties | Use for |
|------|----------------|---------|
| `highlight` | `rects`, `color?`, `content?` | Mark important text |
| `underline` | `rects`, `color?` | Emphasize terms |
| `strikethrough` | `rects`, `color?` | Mark deletions |
| `note` | `x`, `y`, `content`, `color?` | Sticky-note comments |
| `freetext` | `x`, `y`, `content`, `fontSize?` | Visible text on page |
| `rectangle` | `x`, `y`, `width`, `height`, `color?`, `fillColor?` | Box regions |
| `circle` | `x`, `y`, `width`, `height`, `color?`, `fillColor?` | Circle regions |
| `line` | `x1`, `y1`, `x2`, `y2`, `color?` | Draw lines/arrows |
| `stamp` | `x`, `y`, `label`, `color?`, `rotation?` | APPROVED, DRAFT, CONFIDENTIAL, etc. |
| `image` | `imageUrl`, `x?`, `y?`, `width?`, `height?` | **Signatures, initials**, logos |

- `rects` is a list of `[x, y, width, height]` boxes (top-left origin).
- `color` / `fillColor`: `#RRGGBB` hex or a reportlab color name (`yellow`,
  `red`, `black`, ...). Defaults: highlight = yellow at 35% alpha, strokes =
  black, stamp = red.
- `imageUrl` accepts a **local file path or an HTTPS URL** (no `data:` URIs).
  Width/height are auto-detected from the image (aspect ratio preserved) when
  omitted.
- "Update" an annotation = re-run `annotate` from the **source** PDF with a
  corrected batch (the tool never edits an output file in place); "remove" =
  leave the `id` out of the new batch.

## Example batch

```json
{"annotations": [
  {"id": "h1", "type": "highlight", "page": 2,
   "rects": [[72, 120, 300, 14]], "color": "#FFFF00"},
  {"id": "n1", "type": "note", "page": 2, "x": 380, "y": 120,
   "content": "Review 30-day window"},
  {"id": "s1", "type": "stamp", "page": 1, "x": 380, "y": 60,
   "label": "DRAFT", "color": "#FF0000", "rotation": -15}
]}
```

## Auto-find text (equivalent of the old auto-find-text highlight)

```powershell
python pdf_tools.py annotate doc.pdf --find-text "termination clause" --type highlight --out out.pdf
```

Optional: `--page N` (limit to one page), `--color #FFFF00`. The script
locates every occurrence of the query (case-insensitive, across line
fragments) and emits one `highlight` / `underline` / `strikethrough`
annotation per matched fragment. Prefer this over manual `rects` for text
markup.
