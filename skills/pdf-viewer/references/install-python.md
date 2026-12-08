# Install Python + dependencies (Windows, one-time gate)

Run everything through the `bash` tool (PowerShell). First check:

```powershell
python --version
```

If `python` is missing or prints a Microsoft Store stub message, install:

```powershell
winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
python -m pip install --upgrade pip
python -m pip install pypdf reportlab pypdfium2 pillow
python --version
```

Notes:

- If the `python` alias still points to the Store stub, use the launcher
  instead: `py -3.12 -m pip install pypdf reportlab pypdfium2 pillow`, and
  call the script with `py -3.12 pdf_tools.py ...`.
- Smoke-test the toolbox on any PDF:
  `python <skill-dir>\scripts\pdf_tools.py list --dir .`
- Without Python, the pdf-* skills degrade to **view-only** (`browser.open`
  + `read_file`); the agent must state that it cannot edit the PDF.
