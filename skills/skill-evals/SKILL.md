---
name: skill-evals
description: Run, grade, benchmark and iterate on Vibe skills' evals: write test cases under evals/, run them in parallel Vibe sessions (with/without the skill), grade assertions, aggregate benchmark.json, review results in a static HTML viewer, and optimize a skill's description from trigger evals. Use with vibe:skill-creator to test, benchmark or improve an existing skill's performance or triggering.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** this skill runs on Mistral Vibe (Windows). Tools: `bash` (PowerShell / git-bash), `read_file`/`write_file`/`edit`, `run_typescript`, `browser.open`, `start_session`, `read_session`, `get_goal`, `agents.spawn`, `ask_user_question`, `unified_harness_scratchpad`, `todo`, connectors (`connector_gmail`, `connector_google_calendar`, `connector_google_drive_mcp`, `connector_web_search`). Scripts and assets live under `scripts/`, `eval-viewer/`, `references/`, `assets/` relative to this skill's directory.

# Skill Evals

Test, benchmark and iterate on Vibe skills: run eval cases, grade them, compare with a baseline, review results with the user, improve the skill, and optimize its `description` so it triggers at the right times. Pair with `vibe:skill-creator` for authoring; this skill covers the measure-and-improve loop after a draft exists. Stay flexible: if the user just wants to "vibe", do that.

## Style de travail (code mode)

- Orchestrate all independent `start_session` calls (with-skill AND baselines) in ONE turn (≤ 32, `placement: "new_worktree"`, `link: "attached"`); batch beyond that in successive turns.
- Read finished runs back with `read_session`; capture each run's tokens via `get_goal` and wall-clock via `Date.now()` in a single `run_typescript`, write `timing.json` immediately.
- Do aggregation / validation in `run_typescript` when Python is missing; keep intermediate state in the scratchpad, big outputs in workspace files read back with `read_file` (`offset`/`limit`) — never paste raw dumps in the conversation.
- Drive the viewer with `eval-viewer/generate_review.py --static` + `browser.open` on the `file://` URL.

## Guardrails (always apply)

- **Consent before any run.** Evals are real model runs — they cost time and tokens. Before spawning a batch, recap in one message what will run (how many cases × configurations × runs, where outputs go, which model), then get an explicit OK via `ask_user_question`. Never launch a large batch unasked.
- **Duplicate detection.** Before starting a run, check the target run directory (`<workspace>\iteration-N\<case>\<config>\`). If `outputs/`, `grading.json` or `timing.json` already exist there, do not rerun — report the existing results. Keep case names and directory paths stable across iterations: the viewer matches a run to its previous output and feedback by that exact path.
- **Budget limits.** At most 32 `start_session` calls per turn — batch beyond that in successive turns. Default `runs_per_configuration`: 1 while iterating, 3 for a final benchmark. Stop when the user-set budget (number of runs, sessions or wall-clock time) is reached, and say so.
- **No sensitive data persisted outside the conversation.** Never write credentials, PII or health data into workspace files, eval outputs or the scratchpad (`unified_harness_scratchpad` is for intermediate state only — never health data). The user's `evals/` folder and any legacy `evals/evals.json` belong to the user: never edit, convert or delete them unless they explicitly ask.
- **PHI / prescriptions.** If the skill under test touches prescriptions or health data: nothing goes into files or the scratchpad, no medication names in web searches, the consent message lists each datum that will be shared, and stop immediately if a third party (e.g. a pharmacy) refuses AI processing.
- **AI identity disclosure.** Any script, email or call script an eval produces must disclose that it comes from "your AI assistant". The test sessions themselves are AI agents — say so when relevant.

## Workflow (condensé — détails dans references/)

1. **Test cases** — 2-3 realistic prompts per skill, each in `evals/<case-name>/` (prompt.md, case.yaml, graders/, files/). Détails et templates : lire `references/workflow.md` + `references/schemas.md`.
2. **Spawn runs** — with-skill AND baseline sessions in the same turn; write `eval_metadata.json` per case. Recette exacte : `references/vibe-runner.md` ; pas à pas : `references/workflow.md`.
3. **Draft assertions** while runs are in progress — one file per assertion in `graders/`, mirrored in `eval_metadata.json`.
4. **Capture timing** — `timing.json` per run as each session ends (`get_goal` + `Date.now()`).
5. **Grade + aggregate + viewer** — grader session from `references/grader.md` → `grading.json` (fields `text`/`passed`/`evidence`); `python -m scripts.aggregate_benchmark` → `benchmark.json`/`.md` (schéma : `references/schemas.md`); analyst pass : `references/analyzer.md`; viewer : `eval-viewer/generate_review.py --static` + `browser.open`. Détails : `references/workflow.md`.
6. **Read feedback** — `feedback.json` from the viewer (moved into the workspace, or collected via `ask_user_question`). Détails : `references/workflow.md`.
7. **Improve the skill** from the feedback, then rerun into `iteration-<N+1>/`. Détails : `references/improving-skill.md`.
8. **Optimize the description** from trigger evals (20 queries, train/test split, `best_description` by test score). Détails : `references/description-optimization.md` + `references/vibe-runner.md` (loop).
9. **Validate + install** — `python -m scripts.quick_validate <skill-folder>`, then `Copy-Item -Recurse` into `~/.vibe/skills/<name>` (or project `.vibe/skills/`). Détails : `references/install-vibe.md`.

Optional blind A/B comparison between two skill versions: `references/comparator.md` + `references/analyzer.md`.

## Reference files

- `references/vibe-runner.md` — recette d'exécution Vibe (prompts de session exacts, layout, limites, boucle d'optimisation)
- `references/workflow.md` — test cases, steps 1-5, viewer, feedback (déplacé du corps)
- `references/schemas.md` — formats : case folders, evals.json, grading.json, timing.json, benchmark.json, …
- `references/grader.md` / `references/comparator.md` / `references/analyzer.md` — templates de prompts de sessions
- `references/improving-skill.md` — amélioration de la skill (déplacé du corps)
- `references/description-optimization.md` — trigger evals, revue HTML (`assets/eval_review.html`) (déplacé du corps)
- `references/install-vibe.md` — install, validation, spécificités Vibe Desktop (déplacé du corps)
- `scripts/` — `aggregate_benchmark.py`, `generate_report.py`, `quick_validate.py`, `package_skill.py`, `utils.py`, `run_evals.md`
- `eval-viewer/` — `generate_review.py` (`--static`) + `viewer.html` ; `assets/` — `eval_review.html`

Track steps with the `todo` tool. In particular, put "Create test cases and generate the eval viewer (`generate_review.py --static` + `browser.open`) so the human can review them" in your `todo` list.
