---
name: sox-testing
description: Generate SOX sample selections, testing workpapers, and control assessments. Use when planning quarterly or annual SOX 404 testing, pulling a sample for a control (revenue, P2P, ITGC, close), building a testing workpaper template, or evaluating and classifying a control deficiency.
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Templates and reference tables are in `references/templates.md` — read it only when the step needs them.

# SOX Compliance Testing

**Important**: This skill assists with SOX compliance workflows but does not provide audit or legal advice. All testing workpapers and assessments should be reviewed by qualified financial professionals before use in audit documentation.

Generate sample selections, create testing workpapers, document control assessments, and provide testing templates for SOX 404 internal controls over financial reporting.

## Usage

When the user asks for SOX testing, confirm the control area and testing period (they may state them in natural language, e.g. "test revenue controls for 2024-Q4"):

- `control-area` — `revenue-recognition` | `procure-to-pay`/`p2p` | `payroll` | `financial-close` | `treasury` | `fixed-assets` | `inventory` | `itgc` | `entity-level` | `journal-entries` | any specific control ID/name
- `period` — e.g. `2024-Q4`, `2024`, `2024-H2`

## Style de travail (code mode)

Compute sample sizes and random/systematic selections in ONE `run_typescript` program (seeded randomness, return only the selected sample table as compact JSON/markdown) — never dump the full population into the conversation.

## Workflow

1. **Identify controls to test** — present the control matrix (type, frequency, key, risk, CEAVOP assertion). Template : `references/templates.md`.
2. **Determine sample size** — from control frequency and risk. Table : `references/templates.md`.
3. **Generate sample selection** — random (default), systematic, or targeted; document rationale and present the sample table. Template : `references/templates.md`.
4. **Create testing workpaper** — objective, procedures, expected evidence, results, exceptions, conclusion. Template complet : `references/templates.md`.
5. **Common control templates** — pre-built test steps per control area (revenue, P2P, close, ITGC). Liste : `references/templates.md`.
6. **Document control assessment** — classify deficiencies (deficiency / significant deficiency / material weakness). Cadres : `references/templates.md`.
7. **Output** — control matrix + sample selections with methodology + workpaper templates with pre-populated steps + results template + deficiency evaluation framework + suggested remediation actions.
