---
name: audit-support
description: Support SOX 404 compliance: control testing methodology, sample selection, documentation standards. Load when generating testing workpapers, selecting audit samples, classifying control deficiencies, or preparing for internal/external audits.
user-invocable: false
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files live in `references/` next to this `SKILL.md`.

# Audit Support

**Important**: This skill assists with SOX compliance workflows but does not provide audit or legal advice. All testing workpapers and assessments should be reviewed by qualified financial professionals. While "significance" and "materiality" are context-specific concepts that are ultimately assessed by auditors, this skill is intended to assist professionals in the creation and evaluation of effective internal controls and documentation for audits.

SOX 404 end-to-end workflow: scope significant accounts and assertions → assess risk → identify controls → test design and operating effectiveness → evaluate and classify deficiencies → document and report. Detailed references in `references/`.

## Workflow

1. **Scoping & risk assessment** — significant accounts (quantitative + qualitative factors), relevant assertions per account type, design vs operating effectiveness. Details: `references/methodology.md`.
2. **Sample selection** — random / targeted / haphazard / systematic methods, sample-size table by control frequency and risk, factors that increase sample size. Details: `references/sample-selection.md`.
3. **Workpaper documentation** — control identification, test design, execution, conclusion, sign-off; evidence standards (sufficient vs insufficient); file organization tree. Details: `references/documentation-standards.md`.
4. **Deficiency classification** — deficiency vs significant deficiency vs material weakness (indicators), aggregation analysis, remediation steps. Details: `references/deficiency-classification.md`.
5. **Control types** — ITGCs (access, change management, operations), manual, automated, IT-dependent manual (IPE testing), entity-level. Details: `references/control-types.md`.

## Style de travail (code mode)

Compute sample sizes, sampling intervals and random/systematic draws in a single `run_typescript` program (seeded RNG), and return only the compact sample list (IDs + method) — never paste the full population into the conversation. Workpapers and matrices are written with `write_file`; large extracts go to files read back with `read_file` offset/limit.
