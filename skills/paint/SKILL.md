---
name: paint
description: Paint an original image in a watercolor style by writing code, not by calling an image model. Use when the user asks you to draw, paint, sketch, or make a picture of something and there is no image-generation tool available, or when they ask for a painting, watercolor, or illustration you can iterate on. Do not use for charts, diagrams, UI mockups, or requests to edit an existing photograph.
license: Complete terms in LICENSE.txt
---

> **Vibe note** — Tools available: `bash` (PowerShell; git-bash is installed with Git and runs heredocs/`cat > file <<'EOF'`), `read_file` (returns the image itself for image files), `write_file`/`edit`, `run_typescript`, the `browser` plugin. Support files are in this skill's directory — `reference.md`, `render.py`, `paintkit/`, `examples/full_scene.py` — reference them with paths relative to the skill directory. Python deps (`opencv-python`, `numpy`) install via `pip install` through the `bash` tool.

# Code-drawn watercolor

You paint by writing a short Python function against `paintkit.Canvas`, an OpenCV watercolor toolkit bundled with this skill. Geometry is seeded, so you can look at the output, fix the two worst things, and re-render the same painting with only your edit changed.

**Read `reference.md` in this skill directory once before your first scene** — it documents every primitive. `examples/full_scene.py` is a worked 18-element scene that uses every primitive; skim it for patterns before starting. Do not paste either into the conversation.

## Workflow

1. **Write the scene** to `scene.py` in your working directory with `write_file` (or a heredoc via git-bash): a `paint(cv: Canvas)` function using the primitives, back to front.
2. **Render a quick preview** via `bash`: `python render.py scene.py -o preview.png --scale 0.5 --seed 1`
3. **Look at it**: `read_file` on `preview.png` — it returns the image itself. The `bash` tool returns only stdout, so without this step you never see what you drew.
4. **Critique and revise**: name the two worst things, edit only those lines in `scene.py`, re-render, look again. Two or three rounds is usually enough.
5. **Render full size and deliver**: `python render.py scene.py -o out.png --width 1600 --height 900 --seed 1`; give the user the paths of `out.png` and `scene.py` (the editable source — "make the sky darker" stays an edit, not a new painting), and open `out.png` with the `browser` plugin if they want.

## Style de travail (code mode)

- Renders via `bash` (one command per render; long renders in background with `process.start` + `process.output`). Never paste scene source or image bytes in the conversation — `write_file`/`edit` for `scene.py`, `read_file` for the PNG.

## Keeping the transcript clean

Write and edit `scene.py` through `write_file`/`edit`; a collapsed tool call is a few lines in the transcript.

## Painting well

Work back to front and light to dark. Reserve whites by leaving paper unpainted or with a white `outline`; there is no white pigment. Two thin `watercolor_blob` layers read better than one heavy `flat_shape`. Distance is cool, low-contrast, wet, soft; foreground is warm, dark, dry, hard-edged. Use `cv.rng` for any procedural placement so the scene stays seeded.

## Budget

The `bash` tool has a wall-clock budget of roughly 300 s per call; a full 18-element scene renders in about a second at 1600×900. Use `--scale 0.5` while iterating.
