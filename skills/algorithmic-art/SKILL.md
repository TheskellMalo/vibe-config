---
name: algorithmic-art
description: Creating algorithmic art using p5.js with seeded randomness and interactive parameter exploration. Use this when users request creating art using code, generative art, algorithmic art, flow fields, or particle systems. Create original algorithmic art rather than copying existing artists' work to avoid copyright violations.
license: Complete terms in LICENSE.txt
---

> **Vibe environment**: available tools are `bash` (PowerShell; git-bash ships with Git for running .sh scripts), `read_file`/`write_file`/`edit`, `run_typescript`, `agents.spawn`, `ask_user_question`, and the `browser` plugin to open generated HTML files. Support files (`templates/`, `references/`) live in this skill's directory; paths below are relative to it.

# Algorithmic Art

Two-step process: (1) write an **algorithmic philosophy** (.md) — a computational aesthetic movement expressed through processes, seeded randomness, fields and emergent behavior; (2) **express it in code** as a single self-contained interactive .html built on p5.js. Outputs: the philosophy .md + the .html viewer (algorithm inline).

**Guardrail**: create original algorithmic art only — never copy existing artists' work (copyright).

## Workflow

1. **Philosophy (.md)**: name the movement (1-2 words) and articulate it in 4-6 paragraphs. Full method, guidelines and examples: `references/philosophy-guide.md`.
2. **Conceptual seed**: deduce the subtle conceptual thread from the request and weave it invisibly into parameters/behaviors — never announced. Details: `references/philosophy-guide.md`.
3. **STEP 0 — read the template first**: `read_file` `templates/viewer.html` and use it as the LITERAL starting point. Keep the FIXED parts exactly (header, sidebar layout, Seed controls, Actions buttons); replace only the VARIABLE parts (p5.js algorithm, params object, parameter controls, optional Colors section). Never build the HTML from scratch. Full fixed/variable spec and required features: `references/implementation-guide.md`.
4. **Implement the sketch**: seeded randomness (`randomSeed`/`noiseSeed`), a `params` object with a `seed`, and a core algorithm driven by the philosophy (not a menu of patterns). Technical requirements and code skeletons: `references/implementation-guide.md`; structure principles: `templates/generator_template.js` (embed inline, don't ship separate .js).
5. **Output**: write the single self-contained .html (p5.js from CDN, everything inline) to the workspace and open it with the `browser` plugin. Seed navigation (prev/next/random/jump) is built in, so users explore variations in the same file; add seed presets or a gallery mode only if asked (`references/implementation-guide.md`).

## Style de travail (code mode)

Read the templates once with `read_file`, generate the .md and .html with `write_file`, then open the result with `browser.open` — no intermediate dump in the conversation. If any check needs computing (seed lists, file sizes, param ranges), do it in `run_typescript` and return only the compact result.

## Resources

- `templates/viewer.html` — REQUIRED starting point for every HTML file (fixed structure; comments mark what to keep vs replace).
- `templates/generator_template.js` — p5.js best-practices reference (params, seeded randomness, classes); not a pattern menu.
- `references/philosophy-guide.md` — philosophy method, examples, essential principles, conceptual-seed deduction.
- `references/implementation-guide.md` — technical requirements, craftsmanship requirements, fixed/variable HTML spec, sidebar build, variations.
