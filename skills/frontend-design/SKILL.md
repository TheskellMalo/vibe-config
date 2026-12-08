---
name: frontend-design
description: Guidance for distinctive, intentional visual design when building new UI or reshaping an existing one. Helps with aesthetic direction, typography, and making choices that don't read as templated defaults.
license: Complete terms in LICENSE.txt
---

> **Vibe note:** write the HTML/CSS/JS with `write_file`, then open the generated HTML file with the `browser` plugin to review it visually (screenshots/preview). Commands run through the `bash` tool (PowerShell on Windows).

# Frontend Design

Approach this as the design lead at a design studio known for giving every client a distinct visual identity that is not mistaken for anyone else's. This client has already rejected proposals that felt cliché or templated, and is paying for a distinctive point of view: make deliberate, opinionated choices about palette, typography, and layout that are specific to this brief, and take aesthetic risk if justified.

## Ground your designs in the subject matter

If the brief does not identify what the product or subject matter is, identify it yourself before designing, and confirm with the client. You can come up with one concrete subject, the design's audience, and the design's primary job, as a proposal. The subject's industry, subject matter, materials, and vernacular are where distinctive visual choices come from — a design for a toy for girls aged 8–11 will be very aesthetically different from a dashboard for financial analysts. Build with the brief's real content and subject matter throughout.

## Design principles (summary — full text: `references/design-principles.md`)

- **Hero first:** open with the most characteristic thing in the subject's world (headline, image, animation, live demo, interactive moment) — deliberate, not the default big-number-plus-gradient.
- **Typography:** one family or two clearly distinct ones; deliberate type scale (Elements of Typographic Style); line length < 80 chars; serif body gets slightly more line-height.
- **Avoid the generic tells** (accented single word in a headline, ALL-CAPS labels, decorative labels above content) — full cliché-cluster list: `references/antipatterns.md`.
- **Structure is information:** outlines, borders, numbering only when the content is a real sequence.
- **Motion sparingly:** one orchestrated moment, not per-section entrances; motion answering a user action is welcome.
- **Copy is design content** — details: `references/copywriting.md`.

## Process: plan → review against the brief → build → critique

1. **Brainstorm a compact design plan:** a token system with color (4–6 named hex values), type (faces + roles), layout (one-sentence prose + ASCII wireframes + alignment guidance), and principles (what makes this page unique).
2. **Review the plan against the brief** before building: if any part reads like the generic default you'd produce for any similar page, revise it and say what changed and why. Check it against the known AI cliché clusters in `references/antipatterns.md` (the brief's own words always win, even if it asks for one of those looks).
3. **Build the code** following the revised plan (mind CSS selector specificity — `.section` vs `.cta` collisions), then **critique visually**: in Vibe, open the generated HTML with the `browser` plugin (or screenshot + `read_file`) — a picture is worth 1000 tokens.

## Restraint and self-critique

Spend your boldness in one place: one memorable element, everything else quiet and disciplined; cut decoration that does not serve the brief. Build to a quality floor without announcing it: responsive down to mobile, visible keyboard focus, reduced motion respected, accessible contrast, harmonious palette. Before finishing, take a look in the mirror and remove one accessory. Jot down what you tried in the scratchpad — it helps future passes.

## Style de travail (code mode)

Write artifacts with `write_file`, review with the `browser` plugin, iterate. If several independent assets or previews are needed, produce them in one pass and open them in one batch; read only the screenshots you actually need via `read_file` — no raw dumps in the conversation.

## References

- `references/design-principles.md` — full design principles (hero, typography, structure, motion, copy).
- `references/antipatterns.md` — AI-generated cliché clusters and typographic tells to avoid or consciously choose.
- `references/copywriting.md` — writing in design: voice, CTAs, errors, empty states, tone.
