---
name: paint
description: Paint an original image in a watercolor style by writing code, not by calling an image model. Use when the user asks you to draw, paint, sketch, or make a picture of something and there is no image-generation tool available, or when they ask for a painting, watercolor, or illustration you can iterate on. Do not use for charts, diagrams, UI mockups, or requests to edit an existing photograph.
license: Complete terms in LICENSE.txt
---

> **Vibe note** — Tools available: `bash` (PowerShell; git-bash is installed with Git and runs heredocs/`cat > file <<'EOF'`), `read_file` (returns the image itself for image files), `write_file`/`edit`, `run_typescript`, the `browser` plugin. Support files are in this skill's directory — `reference.md`, `render.py`, `paintkit/`, `examples/full_scene.py` — reference them with paths relative to the skill directory. Python deps (`opencv-python`, `numpy`) install via `pip install` through the `bash` tool.

# Code-drawn watercolor

You paint by writing a short Python function against `paintkit.Canvas`, an
OpenCV watercolor toolkit bundled with this skill. Geometry is seeded, so you
can look at the output, fix the two worst things, and re-render the same
painting with only your edit changed.

**Read `reference.md` in this skill directory once before your first scene.**
It documents every primitive. `examples/full_scene.py` is a worked 18-element
scene that uses every primitive; skim it for patterns before starting. Do not
paste either into the conversation.

## Workflow

Run each step with the `bash` tool. Write outputs to your working directory; the skill's support files stay in the skill directory (use paths relative to it, e.g. `python render.py ...`).

1. **Write the scene** to a file in your working directory (with `write_file`, or via `bash` under git-bash):

   ```bash
   cat > scene.py <<'EOF'
   from paintkit import Canvas, hex_rgb

   def paint(cv: Canvas):
       cv.paper_texture(0.05)
       cv.wash(0, int(cv.h * 0.55), hex_rgb("#a7c4d8"), hex_rgb("#e8d7b8"),
               alpha=0.8, mottling=0.4)
       # ... more primitives, back to front
   EOF
   ```

2. **Render a quick preview:**

   ```bash
   python render.py scene.py -o preview.png --scale 0.5 --seed 1
   ```

3. **Look at it.** Call `read_file` on `preview.png` — `read_file` returns the image itself for image files. The `bash` tool returns
   only stdout, so without this step you never see what you drew.

4. **Critique and revise.** Name the two things that read worst (a colour
   that fights the light, a shape that sits in the wrong plane, an edge that
   should be lost) and edit only those lines in `scene.py`. Re-render and look
   again. Two or three rounds is usually enough.

5. **Render full size and deliver:**

   ```bash
   python render.py scene.py -o out.png --width 1600 --height 900 --seed 1
   ```

   Then give the user the absolute paths of `out.png` and `scene.py`, and open `out.png` with the `browser` plugin if they want to view it. The scene file is
   the editable source; keep it so "make the sky darker" is an edit, not a
   new painting.

## Keeping the transcript clean

Write and edit `scene.py` through `write_file`/`edit` (or via `bash` — heredoc under git-bash, or a short
Python `-c` that rewrites the file). Do not paste scene source into the chat
as prose; a collapsed tool call is a few lines in the transcript.

## Painting well

Work back to front and light to dark. Reserve whites by leaving paper
unpainted or with a white `outline`; there is no white pigment. Two thin
`watercolor_blob` layers read better than one heavy `flat_shape`. Distance is
cool, low-contrast, wet, soft; foreground is warm, dark, dry, hard-edged. Use
`cv.rng` for any procedural placement so the scene stays seeded.

## Budget

The `bash` tool has a wall-clock budget of roughly 300 s per call; for longer
renders, launch them in the background with `process.start` and collect output
with `process.output`. A full 18-element
scene renders in about a second at 1600×900. Use `--scale 0.5` while
iterating.
