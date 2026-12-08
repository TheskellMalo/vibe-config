---
name: slack-gif-creator
description: Knowledge and utilities for creating animated GIFs optimized for Slack. Provides constraints, validation tools, and animation concepts. Use when users request animated GIFs for Slack like "make me a GIF of X doing Y for Slack."
license: Complete terms in LICENSE.txt
---

> **Vibe note** — Run the Python utilities in `core/` with `python` via the `bash` tool after `pip install -r requirements.txt` (paths relative to this skill's directory). Slack here is only the output format/constraints, not a connector.

# Slack GIF Creator

Toolkit for creating animated GIFs optimized for Slack: `core/` holds GIFBuilder, validators, easing functions and frame helpers; the detailed drawing/animation knowledge lives in `references/`.

## Slack Requirements

**Dimensions:**
- Emoji GIFs: 128x128 (recommended)
- Message GIFs: 480x480

**Parameters:**
- FPS: 10-30 (lower is smaller file size)
- Colors: 48-128 (fewer = smaller file size)
- Duration: Keep under 3 seconds for emoji GIFs

## Core Workflow

```python
from core.gif_builder import GIFBuilder
from PIL import Image, ImageDraw

# 1. Create builder
builder = GIFBuilder(width=128, height=128, fps=10)

# 2. Generate frames (PIL primitives — circles, polygons, lines, etc.)
for i in range(12):
    frame = Image.new('RGB', (128, 128), (240, 248, 255))
    draw = ImageDraw.Draw(frame)
    # ... draw your animation ...
    builder.add_frame(frame)

# 3. Save with optimization
builder.save('output.gif', num_colors=48, optimize_for_emoji=True)
```

## Style de travail (code mode)

Generate all frames and build/validate the GIF inside ONE `run_typescript`/python program (import the `core/` modules, write the `.gif` to the workspace), then run `core.validators.is_slack_ready` on the result — return only the pass/info summary, never frame dumps.

## Available Utilities (API rapide)

- `core.gif_builder.GIFBuilder` — `GIFBuilder(width,height,fps)`, `.add_frame(img)`, `.add_frames(list)`, `.save(path, num_colors=, optimize_for_emoji=, remove_duplicates=)`
- `core.validators` — `validate_gif(path, is_emoji=, verbose=) -> (passes, info)`, `is_slack_ready(path)`
- `core.easing.interpolate(start, end, t, easing=)` — `linear, ease_in, ease_out, ease_in_out, bounce_out, elastic_out, back_out`
- `core.frame_composer` — `create_blank_frame, create_gradient_background, draw_circle, draw_text, draw_star`

## Details (lire à la demande)

- `references/drawing.md` — user-uploaded images, PIL primitives, making graphics look good
- `references/animation.md` — animation concepts (shake, pulse, bounce, spin, fade, slide, zoom, explode), optimization strategies, philosophy

## Dependencies

Install via the `bash` tool (Python/pip are not preinstalled):

```bash
pip install -r requirements.txt
```
