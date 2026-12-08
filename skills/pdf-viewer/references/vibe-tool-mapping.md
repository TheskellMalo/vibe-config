# Vibe tool mapping — pdf-viewer (replaces the old local viewer server)

Detail of the section moved out of `SKILL.md`.

| Old viewer action | Vibe equivalent |

|---|---|

| open in the live viewer | `browser.open('file:///C:/.../doc.pdf')` or the HTTPS URL — the user sees the document in their own browser (logins kept); the session "id" is simply the file path |

| list available PDFs | `python pdf_tools.py list --dir <dir>` → JSON `[{"path", "size", "pages"}]` |

| get text (≤ 20 pages) | `read_file` on the PDF, or `python pdf_tools.py text doc.pdf --pages 1-20` |

| screenshot of a page / zoom | `python pdf_tools.py render doc.pdf --pages 1,3-5 --scale 2 --out render\` → PNG per page, then `read_file` the PNG (the image is returned to the model); `--scale 0.5–3.0` = zoom |

| add / update / remove annotations | `python pdf_tools.py annotate doc.pdf --ann batch.json --out doc.annotated.pdf` — one batch = one call (schema: `annotations.md`). "Update/remove" = re-run from the **source** PDF with a corrected batch; the tool never edits an output in place and rejects duplicate ids |

| auto-find text and highlight it | `python pdf_tools.py annotate doc.pdf --find-text "termination clause" --type highlight [--page N] [--color #FFFF00]` |

| list form fields + fill them | `python pdf_tools.py fields doc.pdf` → JSON `[{name, type, page, rect}]`; then `python pdf_tools.py fill doc.pdf --set Name=John --set c1_1=true --out doc.filled.pdf` (checkbox/radio: `true`/`false` or the option string) |

| prompt the user for form values upfront | `fields` first, then one grouped `ask_user_question` with the detected fields, then `fill` |

| place a signature/initials image | `python pdf_tools.py sign doc.pdf --image sig.png --page 3 --x 400 --y 700 --width 150 --out doc.signed.pdf` |

| navigate / search | `browser.open` + `read_file`; in-document search via `text` / `--find-text` |

| "download from the viewer toolbar" | `browser.open` the `--out` file and announce its path |
