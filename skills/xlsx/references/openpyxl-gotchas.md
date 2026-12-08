# openpyxl gotchas — détail

Déplacé depuis le corps du SKILL.md.

- **Reading a model takes two loads.** `data_only=True` yields cached values with the formulas gone; the default yields formula strings with no values. One pass cannot give you both.
- **`data_only=True` is destructive if you save.** That workbook has no formulas left, so saving replaces every one with a literal — permanently.
- **`data_only=True` on a file openpyxl just wrote returns `None` everywhere** — run `recalc.py` first. (A formula whose result is `""` also reads back as `None`.)
- **Merged cells: write the top-left anchor only.** Every other cell in the range is a `MergedCell` whose `.value` is read-only.
- **`.xlsm` loses its macros unless you pass `keep_vba=True`** to `load_workbook`.
- **A sheet name containing a space must be quoted** in a cross-sheet reference: `='Assumptions Inputs'!$B$5`. Unquoted, it evaluates to `#VALUE!`.
- **Saving an upload drops its text boxes, shapes and slicers.** First search `xl/drawings/` for `<xdr:sp ` (with the space) and look for an `xl/slicers/` part; if found, tell the user or edit the sheet XML directly.
- **Nothing mends a malformed workbook**: an unclosed quote in a number format (`'0.00 \"USD'`), a defined name starting with `=`, or duplicate or empty table headers are saved as written, and Excel may offer to repair the file.
- **Partly bold or italic cell text is flattened** unless `load_workbook(rich_text=True)`; such a `.value` is then a `CellRichText`, not a `str`.
- **Symbol and Wingdings text reads as the letter stored, not the sign shown**: "250 µg" reads `250 mg` and a tick reads `ü` in `markitdown`, `pandas` and `openpyxl`. Before you quote units or save an upload, run `python scripts/symbol_rows.py file.xlsx`. It prints the affected rows, with Greek letters as drawn and other signs marked (`[Wingdings font: ü]`). Take their text from there, read unlisted rows as stored, and load with `rich_text=True` if you will save, or the file itself will show mg. If it finds none, don't mention it.
- **Every new formula needs its own `number_format`** (date, %, currency): nothing infers it, so a date shows as `45337` and 30% as `0.3`.
- **On every new chart set `chart.roundedCorners = False`, `.overlay = False` on its legend and on each title you gave it (`chart.legend`, `chart.title`, `chart.x_axis.title`…), and, if it has axes (not pie or doughnut), `chart.x_axis.delete = False` and `chart.y_axis.delete = False`**, or Excel may draw the title or legend over the plot, round the frame, or draw no axes.
- **With a `DateAxis`, set `chart.y_axis.crossAx = 500`**, or Excel may offer to repair the file.
- **Saving an upload also drops EMF and WMF pictures and reduces threaded and formatted comments to plain notes**; `rich_text=True` covers cells only. First look for `.emf` or `.wmf` under `xl/media/`, an `xl/threadedComments/` part, or `<b/>` or `<i/>` in `xl/comments*.xml`; if found, tell the user or edit the XML directly.
