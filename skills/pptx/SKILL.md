---
name: pptx
description: "Use this skill for any .pptx or .potx file — input, output or both: create, read, edit, merge, split or template decks incl. notes. Trigger on any PowerPoint request or a .pptx/.potx filename; Vibe has no slides feature, so this skill makes the .pptx file."
license: Complete terms in LICENSE.txt
---

> **Vibe note:** run all commands through `bash` (PowerShell on Windows; `node`/`python` via `bash`, git-bash for .sh-style commands). Read images with `read_file` (it returns the image), write files with `write_file`/`edit`, spawn sub-agents with `agents.spawn`, open previews with the `browser` plugin. Support scripts live under `scripts/` relative to this skill's directory — Vibe reports the base directory when the skill loads; from `bash`, `cd` into it first or use absolute paths.

# PPTX creation, editing, and analysis

Vibe has no built-in slide-deck feature: whenever a .pptx/.potx file is involved — as input, output, or both — create, read, edit, template, merge, split or convert it with this skill. A `.pptx` is a ZIP archive of XML files. Choose the approach by task:

| Task | Approach | Détails |
|---|---|---|
| **Create** a new deck | Write a `pptxgenjs` script — build a structured deck unless the user wants a throwaway | `references/pptxgenjs-gotchas.md`, `references/structured-decks.md` |
| **Edit** an existing deck / build from a template | unpack → edit `ppt/slides/slideN.xml` → zip | `references/editing-decks.md` |
| **Read** content | `python scripts/slide_text.py deck.pptx`; visual grid: `python scripts/thumbnail.py deck.pptx` | `references/scripts.md` |

## Workflow condensé

1. **Inspect** the input: `slide_text.py` for content, `thumbnail.py` for layouts (full scripts table: `references/scripts.md`).
2. **Build or edit** — pptxgenjs gotchas (hex colors without `#`, one `pptxgen()` per file, chart/axis options, XML escaping): `references/pptxgenjs-gotchas.md`; structured decks (theme, sections, layouts, placeholders): `references/structured-decks.md`; editing & templates (unpack, `add_slide.py`, `clean.py`, re-zip, python-pptx limits, `.ppt` conversion): `references/editing-decks.md`.
3. **Design** — content & flow, color palettes, typography (safe fonts for QA), spacing, avoid-list: `references/design-guidelines.md`.
4. **QA (obligatoire)** — content QA (`slide_text.py`), file QA (`python scripts/office/validate.py deck.pptx`, pass `--original src.pptx` for template-derived decks), visual QA (render via `scripts/office/soffice.py` + `pdftoppm`, inspect every slide image with `read_file`), dependencies: `references/qa.md`.

## Style de travail (code mode)

- Orchestrer les lectures indépendantes d'un deck (`slide_text.py`, `thumbnail.py`, `validate.py`) dans UNE SEULE commande `bash` (appels chaînés) ; filtrer/agrégger le texte extrait dans `run_typescript` et ne renvoyer au contexte qu'un résumé compact.
- Grosses sorties (texte des slides, renders) → fichiers, relus par `read_file` avec `offset`/`limit` ; notes intermédiaires dans le scratchpad ; jamais de dump brut dans la conversation.

## Guardrails qualité (résumé — détails dans les references/)

- Toujours lancer `python scripts/office/validate.py deck.pptx` après `writeFile()` (avec `--original src.pptx` si le deck vient d'un template) ; corriger dans le générateur, jamais en éditant le XML packé à la main.
- QA visuelle obligatoire : rendre les slides en images et toutes les inspecter — overflow de texte en premier. Ne jamais réordonner les enfants de `<p:presentation>` ; les couleurs hex ne commencent jamais par `#`.
