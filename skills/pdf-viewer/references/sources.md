# Supported sources

- **Local files** — any path inside the trusted workspace (the old "client
  MCP roots" restriction is gone). Open visually with
  `browser.open('file:///C:/.../doc.pdf')`.
- **arXiv** — `https://arxiv.org/abs/<id>` auto-converts to
  `https://arxiv.org/pdf/<id>` (rule kept from the original).
- **Any direct HTTPS PDF URL** (bioRxiv, Zenodo, OSF, ...) — use the direct
  PDF link, not the landing page. View with `browser.open(url)`; if a local
  copy is needed for `pdf_tools.py`, download it into the workspace first:

  ```powershell
  Invoke-WebRequest -Uri "https://.../paper.pdf" -OutFile ".\paper.pdf"
  ```

# Python prerequisite

`pdf_tools.py` needs Python 3 plus `pypdf`, `reportlab`, `pypdfium2`,
`pillow`. One-time install gate: see `install-python.md` (winget + pip).
Without Python, the pdf-* skills degrade to **view-only** (`browser.open` +
`read_file`) and the agent must say it cannot modify the PDF.
