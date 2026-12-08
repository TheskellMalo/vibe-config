---
name: variance-analysis
description: Decompose financial variances into drivers with narrative explanations and waterfall analysis. Use when analyzing budget vs. actual, period-over-period changes, revenue or expense variances, or preparing variance commentary for leadership.
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Decomposition formulas, thresholds, narrative and waterfall templates are in `references/` — read them only when the step needs them.

# Variance Analysis

**Important**: This skill assists with variance analysis workflows but does not provide financial advice. All analyses should be reviewed by qualified financial professionals before use in reporting.

Techniques for decomposing variances, materiality thresholds, narrative generation, waterfall chart methodology, and budget vs actual vs forecast comparisons.

## Style de travail (code mode)

Do every computation (price/volume, rate/mix, headcount, waterfall reconciliation, MAPE) in ONE `run_typescript` program over the input numbers; return only the compact driver table / narrative figures, never the raw input dump. Redirect any large ledger extract to a file and aggregate in the sandbox.

## Workflow

1. **Decompose the variance** — pick the right decomposition (price/volume, rate/mix, headcount/comp, spend category). Formulas + examples : `references/decomposition.md`.
2. **Set materiality thresholds & prioritize** — which variances need investigation and in what order. Tables : `references/narrative.md`.
3. **Write the narrative** for each material variance (structure, quality checklist, anti-patterns). Détails : `references/narrative.md`.
4. **Build the waterfall / bridge** — data structure, text waterfall, reconciliation table, best practices. Détails : `references/waterfall.md`.
5. **Compare budget vs actual vs forecast** — three-way framework, when to use each basis, forecast accuracy (MAPE), variance trending. Détails : `references/waterfall.md`.
