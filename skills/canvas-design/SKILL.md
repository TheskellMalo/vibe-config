---
name: canvas-design
description: Create beautiful visual art in .png and .pdf documents using design philosophy. You should use this skill when the user asks to create a poster, piece of art, design, or other static piece. Create original visual designs, never copying existing artists' work to avoid copyright violations.
license: Complete terms in LICENSE.txt
---

> **Vibe environment**: available tools are `bash` (PowerShell; git-bash ships with Git for running .sh scripts), `read_file`/`write_file`/`edit`, `run_typescript`, `agents.spawn`, `ask_user_question`, and the `browser` plugin to view rendered files. Support files (`canvas-fonts/`, `references/`, LICENSE.txt) live in this skill's directory; paths below are relative to it.

# Canvas Design

Two-step process: (1) write a **design philosophy** (.md) — an aesthetic movement expressed through form, space, color, composition and minimal text; (2) **express it visually** as a single-page .pdf or .png. Outputs: the philosophy .md + the visual file.

**Guardrail**: create original visual designs only — never copy existing artists' work (copyright).

## Workflow

1. **Philosophy (.md)**: name the movement (1-2 words), articulate it in 4-6 paragraphs covering space/form, color/material, scale/rhythm, composition/balance, visual hierarchy; text sparse and visual-first. Method, guidelines and examples: `references/philosophy-guide.md`.
2. **Subtle reference**: deduce the conceptual thread from the request and weave it invisibly into form, color, composition — never announced. Details: `references/philosophy-guide.md`.
3. **Canvas (.pdf/.png)**: one single highly visual page, design-forward, systematic/repeating visual language, sparse clinical typography, limited cohesive palette; nothing off-page or overlapping; use fonts from `canvas-fonts/`; render with a Python script via `bash` (reportlab/Pillow, `pip install` if needed), save to the workspace, check the render with the `browser` plugin. Full guidance, craftsmanship bar, final refinement pass, multi-page option: `references/canvas-guidelines.md`.
4. **Final step**: take a second refinement pass on the existing composition (crisper, more cohesive) rather than adding elements — museum-masterpiece standard.

## Style de travail (code mode)

Generate the rendering script and run it via `bash` (pip installs included), write outputs with `write_file`, and verify the render by opening the file with `browser.open` — return only the compact result (file path, format, dimensions) in the conversation; if measurements/parsing are needed (e.g. font inventory of `canvas-fonts/`), list and filter in `run_typescript`/`bash` and return only the summary.

## Resources

- `canvas-fonts/` — bundled .ttf fonts (+ OFL licenses); pick design-forward fonts here when writing text.
- `references/philosophy-guide.md` — philosophy method, examples, essential principles, subtle-reference deduction.
- `references/canvas-guidelines.md` — canvas creation guidance, typography rules, rendering, final refinement, multi-page.
