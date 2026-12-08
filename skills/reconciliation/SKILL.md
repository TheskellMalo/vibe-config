---
name: reconciliation
description: Reconcile accounts by comparing GL balances to subledgers, bank statements, or third-party data. Use when performing bank reconciliations, GL-to-subledger recs, intercompany reconciliations, or identifying and categorizing reconciling items.
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files live under `references/` relative to this skill's directory.

# Reconciliation

**Important**: This skill assists with reconciliation workflows but does not provide financial advice. All reconciliations should be reviewed by qualified financial professionals before sign-off.

Methodology for account reconciliation — GL-to-subledger, bank reconciliations, intercompany — plus reconciling-item categorization, aging analysis, and escalation. Détails complets : `references/reconciliation-types.md` (types + processus + causes d'écart), `references/reconciling-items.md` (3 catégories d'items, aging, trending, seuils d'escalation), `references/best-practices.md`.

## Workflow condensé (one line per step)

1. **Choose the type** — GL-to-subledger (control account vs subledger), bank (GL cash vs bank statement), or intercompany (entity pairs must net to zero): processus et causes d'écart dans `references/reconciliation-types.md`.
2. **Pull both sides as of the same period-end date** (GL balance + subledger detail / bank statement / entity-pair balances).
3. **Compare and list the differences**, then **categorize each reconciling item**: timing (clears by itself), adjustment required (journal entry), or requires investigation — `references/reconciling-items.md`.
4. **Age the open items** (0-30 / 31-60 / 61-90 / 90+ buckets) and apply your organization's escalation thresholds — tables dans `references/reconciling-items.md`.
5. **Document** (preparer, reviewer, date, explanation of every item) and **follow through** to resolution; run root-cause analysis on recurring items — `references/best-practices.md`.

## Style de travail (code mode)

- Calcul pur / rapprochement de données : tout faire dans `run_typescript` (charger les soldes, apparier, classer, agréger par âge/catégorie) et ne retourner au contexte que le résultat compact (solde ajusté, différence, liste des items) — les gros tableaux intermédiaires vont dans des fichiers ou le scratchpad, relus par `read_file`/`grep`, jamais collés en conversation.
