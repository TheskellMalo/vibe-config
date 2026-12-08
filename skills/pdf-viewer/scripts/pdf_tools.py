#!/usr/bin/env python3
"""
pdf_tools.py - local PDF toolbox for the Vibe `pdf-viewer` skill (Windows).

Dependencies (see references/install-python.md):
    python -m pip install pypdf reportlab pypdfium2 pillow

Subcommands:
    list      list PDFs in a directory (JSON: path/size/pages)
    text      extract text per page (pypdf; default: first 20 pages)
    fields    list form fields (JSON: name/type/page/rect)
    render    render pages to PNG (pypdfium2; --scale = zoom 0.5-3.0)
    fill      fill form fields (--set name=value)          -> new PDF
    annotate  apply an annotation batch (--ann batch.json)
              or auto-find text (--find-text ... --type highlight) -> new PDF
    sign      stamp a signature/initials image            -> new PDF

Conventions:
  * The INPUT file is NEVER overwritten. Mutating subcommands write to --out
    (default: <input-stem>-out.pdf next to the input) and abort if --out
    resolves to the input path.
  * Coordinates are PDF points (1/72 inch), origin TOP-LEFT, Y increasing
    DOWNWARD (the original viewer's convention). US Letter = 612x792.
    Conversion to PDF user space (bottom-left origin) is done internally.
  * Annotation JSON schema: see references/annotations.md (unchanged from
    the original viewer server schema).
  * sign prints the disclaimer: an image stamp is NOT a certified or
    cryptographic digital signature; legal e-signing belongs to the user's
    browser.
"""

import argparse
import json
import os
import sys
from io import BytesIO

DISCLAIMER = ("Disclaimer: This places your signature image on the page. It is "
              "not a certified or cryptographic digital signature. For legally "
              "binding e-signatures, use a dedicated signing service.")


def err(msg):
    print("ERROR: %s" % msg, file=sys.stderr)
    sys.exit(2)


def need(module):
    try:
        return __import__(module)
    except ImportError:
        err("missing dependency '%s' - install it first: "
            "python -m pip install pypdf reportlab pypdfium2 pillow "
            "(see references/install-python.md)" % module)


def default_out(pdf_path):
    d, f = os.path.split(os.path.abspath(pdf_path))
    stem = os.path.splitext(f)[0]
    return os.path.join(d, stem + "-out.pdf")


def check_out(pdf_path, out):
    """Resolve --out (default <name>-out.pdf); refuse to overwrite the input."""
    out = out or default_out(pdf_path)
    if os.path.abspath(out) == os.path.abspath(pdf_path):
        err("refusing to overwrite the input PDF - choose a different --out")
    parent = os.path.dirname(os.path.abspath(out))
    if parent and not os.path.isdir(parent):
        os.makedirs(parent, exist_ok=True)
    return out


def parse_pages(spec, total):
    """'1,3-5' -> set of 0-based page indexes, clamped to [0, total)."""
    if not spec:
        return set()
    out = set()
    for part in str(spec).split(","):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            a, b = part.split("-", 1)
            out.update(range(int(a) - 1, int(b)))
        else:
            out.add(int(part) - 1)
    return {i for i in out if 0 <= i < total}


def parse_color(c, fallback):
    from reportlab.lib import colors
    if not c:
        return fallback
    c = str(c).strip()
    if c.startswith("#"):
        return colors.HexColor(c)
    return getattr(colors, c.lower(), fallback)


# ---------------------------------------------------------------- list

def cmd_list(a):
    need("pypdf")
    from pypdf import PdfReader
    root = os.path.abspath(a.dir)
    if not os.path.isdir(root):
        err("not a directory: %s" % root)
    out = []
    for dirpath, _dirnames, files in os.walk(root):
        for f in sorted(files):
            if f.lower().endswith(".pdf"):
                p = os.path.join(dirpath, f)
                try:
                    n = len(PdfReader(p, strict=False).pages)
                except Exception:
                    n = None
                out.append({"path": p, "size": os.path.getsize(p), "pages": n})
    print(json.dumps(out, indent=2, ensure_ascii=False))


# ---------------------------------------------------------------- text

def cmd_text(a):
    from pypdf import PdfReader
    r = PdfReader(a.pdf)
    total = len(r.pages)
    if a.pages:
        pages = parse_pages(a.pages, total)
    else:
        pages = set(range(min(20, total)))  # old viewer cap: max 20 pages/call
    for i in sorted(pages):
        print("--- page %d ---" % (i + 1))
        print(r.pages[i].extract_text() or "")


# ---------------------------------------------------------------- fields

def cmd_fields(a):
    from pypdf import PdfReader
    r = PdfReader(a.pdf)
    fields = r.get_fields() or {}
    page_of, rect_of = {}, {}
    for idx, page in enumerate(r.pages):
        annots = page.get("/Annots")
        if not annots:
            continue
        for ref in annots:
            o = ref.get_object()
            t = o.get("/T")
            if t is None:
                continue
            name = str(t)
            page_of[name] = idx + 1
            rect = o.get("/Rect")
            if rect is not None:
                rect_of[name] = [round(float(v), 2) for v in rect]
    out = []
    for name, f in fields.items():
        ft = str(f.get("/FT", ""))
        if ft == "/Btn":
            ff = int(f.get("/Ff", 0) or 0)
            typ = "radio" if (ff & (1 << 15)) else "checkbox"
        else:
            typ = {"/Tx": "text", "/Ch": "choice", "/Sig": "signature"}.get(
                ft, ft or "unknown")
        out.append({"name": name, "type": typ,
                    "page": page_of.get(name), "rect": rect_of.get(name)})
    print(json.dumps(out, indent=2, ensure_ascii=False))


# ---------------------------------------------------------------- render

def cmd_render(a):
    pdfium = need("pypdfium2")
    pdf = pdfium.PdfDocument(a.pdf)
    total = len(pdf)
    pages = parse_pages(a.pages, total) if a.pages else {0}
    outdir = a.out or "render"
    os.makedirs(outdir, exist_ok=True)
    stem = os.path.splitext(os.path.basename(a.pdf))[0]
    scale = float(a.scale)
    if not (0.1 <= scale <= 10.0):
        err("--scale out of range (use 0.5-3.0)")
    for i in sorted(pages):
        page = pdf[i]
        img = page.render(scale=scale).to_pil()
        p = os.path.join(outdir, "%s_p%d.png" % (stem, i + 1))
        img.save(p)
        print(p)


# ---------------------------------------------------------------- fill

def cmd_fill(a):
    from pypdf import PdfReader, PdfWriter
    out = check_out(a.pdf, a.out)
    sets = {}
    for s in (a.sets or []):
        if "=" not in s:
            err("--set expects name=value, got: %r" % s)
        k, v = s.split("=", 1)
        sets[k.strip()] = v
    if not sets:
        err("nothing to fill - pass at least one --set name=value")
    reader = PdfReader(a.pdf)
    fields = reader.get_fields() or {}
    for name in sets:
        if name not in fields:
            err("no such form field: %s (run `fields` to list them)" % name)
    writer = PdfWriter()
    writer.append(reader)
    for page in writer.pages:
        annots = page.get("/Annots")
        if not annots:
            continue
        updates = {}
        for ref in annots:
            o = ref.get_object()
            t = o.get("/T")
            if t is None or str(t) not in sets:
                continue
            name = str(t)
            value = sets[name]
            f = fields.get(name) or {}
            if str(f.get("/FT", "")) == "/Btn":
                ff = int(f.get("/Ff", 0) or 0)
                if ff & (1 << 15):  # radio: value = option string
                    updates[name] = "/" + value.lstrip("/")
                elif value.lower() in ("true", "1", "yes", "on"):
                    on = "/Yes"
                    ap = o.get("/AP")
                    if ap is not None:
                        n = ap.get_object().get("/N")
                        if n is not None:
                            keys = [str(k) for k in n.get_object().keys()
                                    if str(k) != "/Off"]
                            if keys:
                                on = keys[0]
                    updates[name] = on
                else:
                    updates[name] = "/Off"
            else:
                updates[name] = value
        if updates:
            writer.update_page_form_field_values(page, updates,
                                                auto_regenerate=False)
    try:
        writer.set_need_appearances_writer(True)
    except Exception:
        pass
    with open(out, "wb") as fh:
        writer.write(fh)
    print(out)


# ---------------------------------------------------------------- annotate

def _is_url(s):
    s = str(s).lower()
    return s.startswith("http://") or s.startswith("https://")


def _load_image(image_url):
    from reportlab.lib.utils import ImageReader
    if _is_url(image_url):
        import urllib.request
        with urllib.request.urlopen(image_url) as resp:
            data = resp.read()
        return ImageReader(BytesIO(data))
    return ImageReader(image_url)


def _image_size(image_url):
    from PIL import Image
    if _is_url(image_url):
        import urllib.request
        with urllib.request.urlopen(image_url) as resp:
            data = resp.read()
        with Image.open(BytesIO(data)) as im:
            return im.size
    with Image.open(image_url) as im:
        return im.size


def _draw_annotation(c, ann, W, H):
    """Draw one annotation (top-left origin, Y down) on a reportlab canvas."""
    from reportlab.lib import colors
    t = str(ann.get("type", "")).lower()
    color = parse_color(ann.get("color"), None)
    if t in ("highlight", "underline", "strikethrough"):
        rects = ann.get("rects") or []
        if color is None:
            color = colors.yellow if t == "highlight" else colors.black
        for r in rects:
            x, y, w, h = [float(v) for v in list(r)[:4]]
            px, py = x, H - y - h  # top-left -> PDF user space
            if t == "highlight":
                try:
                    c.setFillAlpha(0.35)
                except Exception:
                    pass
                c.setFillColor(color)
                c.rect(px, py, w, h, stroke=0, fill=1)
                try:
                    c.setFillAlpha(1.0)
                except Exception:
                    pass
            else:
                c.setStrokeColor(color)
                c.setLineWidth(1)
                ly = py if t == "underline" else py + h / 2.0
                c.line(px, ly, px + w, ly)
    elif t == "note":
        x, y = float(ann.get("x", 0)), float(ann.get("y", 0))
        c.setFillColor(color or colors.yellow)
        c.rect(x, H - y - 12, 12, 12, stroke=1, fill=1)
        c.setFillColor(colors.black)
        c.setFont("Helvetica", 10)
        c.drawString(x + 16, H - y - 10, str(ann.get("content", "")))
    elif t == "freetext":
        x, y = float(ann.get("x", 0)), float(ann.get("y", 0))
        fs = float(ann.get("fontSize", 12) or 12)
        c.setFillColor(color or colors.black)
        c.setFont("Helvetica", fs)
        c.drawString(x, H - y - fs, str(ann.get("content", "")))
    elif t == "rectangle":
        x = float(ann.get("x", 0)); y = float(ann.get("y", 0))
        w = float(ann.get("width", 0)); h = float(ann.get("height", 0))
        px, py = x, H - y - h
        fill = parse_color(ann.get("fillColor"), None)
        c.setStrokeColor(color or colors.black)
        c.setLineWidth(1)
        if fill is not None:
            c.setFillColor(fill)
            c.rect(px, py, w, h, stroke=1, fill=1)
        else:
            c.rect(px, py, w, h, stroke=1, fill=0)
    elif t == "circle":
        x = float(ann.get("x", 0)); y = float(ann.get("y", 0))
        w = float(ann.get("width", 0)); h = float(ann.get("height", 0))
        px, py = x, H - y - h
        fill = parse_color(ann.get("fillColor"), None)
        c.setStrokeColor(color or colors.black)
        c.setLineWidth(1)
        if fill is not None:
            c.setFillColor(fill)
            c.ellipse(px, py, px + w, py + h, stroke=1, fill=1)
        else:
            c.ellipse(px, py, px + w, py + h, stroke=1, fill=0)
    elif t == "line":
        x1 = float(ann.get("x1", 0)); y1 = float(ann.get("y1", 0))
        x2 = float(ann.get("x2", 0)); y2 = float(ann.get("y2", 0))
        c.setStrokeColor(color or colors.black)
        c.setLineWidth(1.5)
        c.line(x1, H - y1, x2, H - y2)
    elif t == "stamp":
        x, y = float(ann.get("x", 0)), float(ann.get("y", 0))
        label = str(ann.get("label", ""))
        rot = float(ann.get("rotation", 0) or 0)
        c.saveState()
        c.translate(x, H - y)
        c.rotate(rot)
        c.setFont("Helvetica-Bold", 24)
        c.setFillColor(color or colors.red)
        c.drawString(0, 0, label)
        c.restoreState()
    elif t == "image":
        url = ann.get("imageUrl") or ann.get("image")
        if not url:
            err("image annotation needs imageUrl")
        x = float(ann.get("x", 0)); y = float(ann.get("y", 0))
        iw, ih = _image_size(url)
        w = float(ann.get("width") or iw)
        h = float(ann.get("height") or (w * ih / float(iw)))
        c.drawImage(_load_image(url), x, H - y - h, width=w, height=h,
                    mask="auto")
    else:
        err("unknown annotation type: %r" % ann.get("type"))


def _find_text_annotations(pdf_path, query, ann_type, page, color):
    """Locate every occurrence of `query` (case-insensitive) and emit one
    text-markup annotation per matched fragment. Equivalent of the old
    auto-find-text highlight."""
    from pypdf import PdfReader
    r = PdfReader(pdf_path)
    total = len(r.pages)
    pages = [page - 1] if page else range(total)
    q = query.lower()
    anns = []
    n = 0
    for pidx in pages:
        if pidx < 0 or pidx >= total:
            continue
        pageobj = r.pages[pidx]
        H = float(pageobj.mediabox.height)
        frags = []

        def visitor(text, cm, tm, font_dict, font_size, _frags=frags):
            if text and text.strip():
                _frags.append((text, float(tm[4]), float(tm[5]),
                               float(font_size or 12)))

        pageobj.extract_text(visitor_text=visitor)
        joined = "".join(f[0] for f in frags)
        idxmap = []
        for i, f in enumerate(frags):
            idxmap.extend([i] * len(f[0]))
        start = 0
        while True:
            pos = joined.lower().find(q, start)
            if pos < 0:
                break
            end = pos + len(q)
            for fi in sorted(set(idxmap[pos:end])):
                text, x, y, fs = frags[fi]
                w = max(len(text) * fs * 0.5, 4.0)
                n += 1
                anns.append({
                    "id": "ft%d" % n,
                    "type": ann_type or "highlight",
                    "page": pidx + 1,
                    "rects": [[x, H - y - fs, w, fs]],  # top-left origin
                    "color": color or "#FFFF00",
                })
            start = end
    if not anns:
        err("no text found matching %r" % query)
    return anns


def cmd_annotate(a):
    from pypdf import PdfReader, PdfWriter
    need("reportlab")
    from reportlab.pdfgen import canvas as rl_canvas
    if a.ann:
        with open(a.ann, "r", encoding="utf-8") as fh:
            data = json.load(fh)
        anns = data["annotations"] if isinstance(data, dict) else data
        if not isinstance(anns, list) or not anns:
            err("batch must be a non-empty list (or {\"annotations\": [...]})")
    else:
        anns = _find_text_annotations(a.pdf, a.find_text, a.type, a.page,
                                      a.color)
    ids = [str(x.get("id")) for x in anns]
    if len(set(ids)) != len(ids):
        err("duplicate annotation ids in batch: %s" % ", ".join(ids))
    out = check_out(a.pdf, a.out)
    reader = PdfReader(a.pdf)
    writer = PdfWriter()
    writer.append(reader)
    by_page = {}
    for ann in anns:
        try:
            pidx = int(ann.get("page", 1)) - 1
        except Exception:
            err("annotation page must be an integer: %r" % ann.get("page"))
        by_page.setdefault(pidx, []).append(ann)
    for pidx, items in sorted(by_page.items()):
        if pidx < 0 or pidx >= len(writer.pages):
            err("page out of range: %d" % (pidx + 1))
        page = writer.pages[pidx]
        W = float(page.mediabox.width)
        H = float(page.mediabox.height)
        buf = BytesIO()
        c = rl_canvas.Canvas(buf, pagesize=(W, H))
        for ann in items:
            _draw_annotation(c, ann, W, H)
        c.save()
        buf.seek(0)
        page.merge_page(PdfReader(buf).pages[0])
    with open(out, "wb") as fh:
        writer.write(fh)
    print("applied %d annotation(s) -> %s" % (len(anns), out))


# ---------------------------------------------------------------- sign

def cmd_sign(a):
    from pypdf import PdfReader, PdfWriter
    need("reportlab")
    need("PIL")
    from reportlab.pdfgen import canvas as rl_canvas
    if not a.image:
        err("sign needs --image <png|jpg> (local path or HTTPS URL)")
    out = check_out(a.pdf, a.out)
    iw, ih = _image_size(a.image)
    reader = PdfReader(a.pdf)
    writer = PdfWriter()
    writer.append(reader)
    pages = range(len(writer.pages)) if a.all_pages else [a.page - 1]
    for pidx in pages:
        if pidx < 0 or pidx >= len(writer.pages):
            err("page out of range: %d" % (pidx + 1))
        page = writer.pages[pidx]
        W = float(page.mediabox.width)
        H = float(page.mediabox.height)
        w = float(a.width) if a.width else 150.0
        h = float(a.height) if a.height else w * ih / float(iw)
        x = float(a.x) if a.x is not None else W - w - 50.0
        y = float(a.y) if a.y is not None else H - h - 50.0  # top-left origin
        buf = BytesIO()
        c = rl_canvas.Canvas(buf, pagesize=(W, H))
        c.drawImage(_load_image(a.image), x, H - y - h, width=w, height=h,
                    mask="auto")
        c.save()
        buf.seek(0)
        page.merge_page(PdfReader(buf).pages[0])
    with open(out, "wb") as fh:
        writer.write(fh)
    print(out)
    print(DISCLAIMER)


# ---------------------------------------------------------------- CLI

def build_parser():
    p = argparse.ArgumentParser(
        prog="pdf_tools.py",
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)

    s = sub.add_parser("list", help="list PDFs in a directory (JSON)")
    s.add_argument("--dir", default=".")
    s.set_defaults(func=cmd_list)

    s = sub.add_parser("text", help="extract text per page (default: first 20 pages)")
    s.add_argument("pdf")
    s.add_argument("--pages", default=None,
                   help="e.g. 1-20 or 1,3-5 (max 20 pages per call)")
    s.set_defaults(func=cmd_text)

    s = sub.add_parser("fields", help="list form fields (JSON: name/type/page/rect)")
    s.add_argument("pdf")
    s.set_defaults(func=cmd_fields)

    s = sub.add_parser("render", help="render pages to PNG (default: page 1)")
    s.add_argument("pdf")
    s.add_argument("--pages", default=None, help="e.g. 1 or 1,3-5 (default: 1)")
    s.add_argument("--scale", type=float, default=2.0, help="zoom 0.5-3.0")
    s.add_argument("--out", default=None, help="output directory (default: render/)")
    s.set_defaults(func=cmd_render)

    s = sub.add_parser("fill",
                       help="fill form fields -> new PDF (never overwrites input)")
    s.add_argument("pdf")
    s.add_argument("--set", dest="sets", action="append", default=None,
                   help="name=value (repeatable); checkbox/radio: true/false "
                        "or the option string")
    s.add_argument("--out", default=None,
                   help="output PDF (default: <name>-out.pdf)")
    s.set_defaults(func=cmd_fill)

    s = sub.add_parser("annotate",
                       help="apply an annotation batch -> new PDF "
                            "(never overwrites input)")
    s.add_argument("pdf")
    g = s.add_mutually_exclusive_group(required=True)
    g.add_argument("--ann", default=None,
                   help="batch JSON file (schema: references/annotations.md)")
    g.add_argument("--find-text", default=None,
                   help="auto-find this text and mark it")
    s.add_argument("--type", default="highlight",
                   help="with --find-text: highlight|underline|strikethrough")
    s.add_argument("--page", type=int, default=None,
                   help="with --find-text: limit to this page (1-based)")
    s.add_argument("--color", default=None,
                   help="with --find-text: #RRGGBB or a color name")
    s.add_argument("--out", default=None,
                   help="output PDF (default: <name>-out.pdf)")
    s.set_defaults(func=cmd_annotate)

    s = sub.add_parser("sign",
                       help="stamp a signature/initials image -> new PDF "
                            "(never overwrites input)")
    s.add_argument("pdf")
    s.add_argument("--image", default=None,
                   help="signature image (PNG/JPG, local path or HTTPS URL)")
    s.add_argument("--page", type=int, default=1, help="target page (1-based)")
    s.add_argument("--x", type=float, default=None)
    s.add_argument("--y", type=float, default=None)
    s.add_argument("--width", type=float, default=None)
    s.add_argument("--height", type=float, default=None)
    s.add_argument("--all-pages", action="store_true",
                   help="stamp initials on every page")
    s.add_argument("--out", default=None,
                   help="output PDF (default: <name>-out.pdf)")
    s.set_defaults(func=cmd_sign)
    return p


def main(argv=None):
    args = build_parser().parse_args(argv)
    need("pypdf")
    args.func(args)


if __name__ == "__main__":
    main()
