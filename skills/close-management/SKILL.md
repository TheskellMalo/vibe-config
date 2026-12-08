---
name: close-management
description: Manage the month-end close process with task sequencing, dependencies, and status tracking. Use when planning the close calendar, tracking close progress, identifying blockers, or sequencing close activities by day.
user-invocable: false
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files live in `references/` next to this `SKILL.md`.

# Close Management

**Important**: This skill assists with close management workflows but does not provide financial advice. All close activities should be reviewed by qualified financial professionals.

Month-end close, end to end: pre-close preparation → day-by-day close tasks (T+1 to T+5) sequenced by dependency levels → status tracking and daily standup → metrics, bottlenecks and retrospective. Full checklists and tables in `references/`.

## Workflow

1. **Pre-close** (last 2-3 business days): reminders, cut-off confirmations, sub-system checks, preliminary bank rec, open-PO review, payroll schedule. Checklist: `references/close-checklist.md`.
2. **Close days T+1 → T+5**: run the day-by-day task checklist (entries → reconciliations → adjustments → draft statements → review → hard close/lock → distribution → retrospective). Checklist: `references/close-checklist.md`.
3. **Sequencing**: order tasks by dependency level (Level 1 entries → Level 2 subledger recs → Level 3 balance-sheet recs → Level 4 tax/equity/drafts → Level 5 review/lock); follow the critical path to find the minimum close duration and levers to shorten it. Details: `references/dependencies.md`.
4. **Status tracking**: maintain the dashboard (Task/Owner/Deadline/Status/Blocker/Notes) with status definitions, run the 15-min daily standup, track close metrics over time. Details: `references/status-reporting.md`.
5. **Calendar & improvement**: typical 5-day calendar and 3-day accelerated close (with prerequisites) by day, bottleneck→solution table, retrospective questions. Details: `references/status-reporting.md`.

## Style de travail (code mode)

Build/refresh the close tracker (tasks, owners, deadlines, statuses, blockers) as data processed in a single `run_typescript` program or an .xlsx via the `xlsx` skill — compute on-time %, blocked counts and critical-path delays in the sandbox and return only the compact summary table; the detailed tracker stays in the file, read back with `read_file` offset/limit or filtered greps, never dumped into the conversation.
