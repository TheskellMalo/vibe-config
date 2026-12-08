# Verify the output

Reference for `docx`. After writing a `.docx`, render it and look at it:

```powershell
# drop the ZIP's folder entries first (Word has refused files that have them via cloud co-editing) — python zipfile one-liner:
python -c "import zipfile,shutil; s=zipfile.ZipFile('output.docx'); d=zipfile.ZipFile('tmp.docx','w',zipfile.ZIP_DEFLATED); [d.writestr(i, s.read(i)) for i in s.namelist() if not i.endswith('/')]; s.close(); d.close(); shutil.move('tmp.docx','output.docx')"
python scripts/office/soffice.py --headless --convert-to pdf output.docx
pdftoppm -jpeg -r 100 output.pdf page    # needs Poppler (choco install poppler, or the poppler-windows release); alternatively render pages to PNG with pypdfium2 (see the pdf skill)
Get-ChildItem page-*.jpg                 # then read each image with read_file (read_file returns the image)
```

`pdftoppm` zero-pads page numbers to the width of the page count (`page-01.jpg`…`page-12.jpg`).
