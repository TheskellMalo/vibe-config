# Vibe runner — how evals actually execute on Vibe (Windows)

This is the concrete recipe that replaces the original one-shot runner scripts
(see `scripts/run_evals.md` for why they are not shipped). Everything here runs
with the tools of Mistral Vibe: `start_session`, `agents.spawn`, `read_session`,
`get_goal`, `run_typescript`, `read_file`/`write_file`/`edit`, `bash`
(PowerShell / git-bash), `browser.open`, `ask_user_question`,
`unified_harness_scratchpad`, and the `todo` tool.

Golden rules while running evals:

- **Consent first.** Recap the batch (cases × configurations × runs, output
  location, model) and get an explicit OK via `ask_user_question` before
  spawning. Evals are real, billed model runs.
- **No duplicates.** Check `<workspace>\iteration-N\<case>\<config>\` first;
  if `outputs/` / `grading.json` / `timing.json` exist, reuse them.
- **Limits.** At most 32 `start_session` per turn (batch beyond that).
  Default runs per configuration: 1 while iterating, 3 for a final benchmark.
- **Isolation.** `placement: "new_worktree"` for every run session, so runs
  never touch the user's checkout. `link: "attached"` so results come back.
- **Sensitive data.** Nothing sensitive (credentials, PII, health data) in
  workspace files, outputs or the scratchpad. Never edit the user's
  `evals/evals.json`. Any script/email/call script an eval produces must
  disclose "your AI assistant".

---

## 1. Workspace layout

```
<skill-name>-workspace/                 # sibling of the skill dir, or under the project's .work\
├── skill-snapshot/                     # Copy-Item -Recurse of the skill BEFORE editing (old_skill baseline)
├── iteration-1/
│   ├── <case>/
│   │   ├── eval_metadata.json          # {eval_name, prompt, assertions[]} — rewritten every iteration
│   │   ├── with_skill/                 # run dir when 1 run: holds outputs/, grading.json, timing.json
│   │   │   ├── outputs/
│   │   │   ├── grading.json
│   │   │   └── timing.json
│   │   └── without_skill/              # baseline (or old_skill/)
│   ├── benchmark.json                  # from scripts/aggregate_benchmark.py
│   ├── benchmark.md
│   ├── review.html                     # generate_review.py --static output
│   └── feedback.json                   # downloaded by the user from the viewer, moved here
└── iteration-2/ …
```

Intermediate state that must survive across turns goes to
`unified_harness_scratchpad` (never health data / PII there). The final report
(`benchmark.md` + feedback + history) is written into the workspace.

JSON schemas (grading.json, benchmark.json, timing.json, eval_metadata.json,
feedback.json, comparison-N.json, analysis.json, history.json) are unchanged:
see `references/schemas.md`. `eval-viewer/viewer.html` and
`scripts/aggregate_benchmark.py` read exactly those fields.

---

## 2. Executor session (one per case × configuration)

Start all of them in the same turn. Prompt template — fill the placeholders:

```
You are an executor for an eval run of the skill "<name>".

- Skill path: <absolute path to the skill folder>   (or: "none" for a baseline run)
  If a skill path is given, load the skill first with the `skill` tool (name: <name>)
  or by invoking /<name>, then follow it.
- Task: <the case's prompt, without the settings block of prompt.md>
- Input files: <absolute paths of the case's files/, or "none">
- Save outputs to: <workspace>\iteration-<N>\<case>\<config>\outputs\
- Outputs to save: <what the user cares about — e.g. "the .docx file", "the final CSV">
- Also write <workspace>\iteration-<N>\<case>\<config>\outputs\metrics.json
  with {tool_calls, total_tool_calls, total_steps, files_created, errors_encountered,
  output_chars, transcript_chars} and outputs\user_notes.md if you have
  uncertainties / workarounds to flag.

Work autonomously until the task is complete. Do not ask questions.
```

`config` is `with_skill`, `without_skill` (new skill: no skill path) or
`old_skill` (improving: point at `<workspace>\skill-snapshot`).

Call shape:

```
start_session({
  prompt: <template above, filled>,
  placement: "new_worktree",
  link: "attached",
  title: "eval <case> <config>"
  # model: only if the user asked for a specific one, e.g. "mistral-large-4-0"
})
```

When a session ends, read it back with `read_session(session_id,
include_tool_calls: true)` to get the transcript, then write
`<run-dir>\timing.json`:

```json
{
  "total_tokens": <from get_goal on that session>,
  "duration_ms": <(end - start) * 1000, measured with Date.now() in run_typescript>,
  "total_duration_seconds": <seconds>
}
```

---

## 3. Grader session (one per run dir)

Prompt = the full content of `references/grader.md` + this block:

```
Parameters:
- expectations: <the case's assertions, one string each — from eval_metadata.json
  and the case's graders/*.md, excluding the placeholder>
- transcript: session id <executor-session-id> — read it with
  read_session(<id>, include_tool_calls: true)
- outputs_dir: <workspace>\iteration-<N>\<case>\<config>\outputs\
Write the grading JSON to <workspace>\iteration-<N>\<case>\<config>\grading.json
(expectations[] entries MUST use the fields text / passed / evidence).
```

Or grade inline yourself if the case has few assertions. Programmatic
assertions (file exists, regex, JSON field): write a small script instead —
Python via `bash` if installed (see install gate), otherwise `run_typescript`.

---

## 4. Aggregation + analyst pass

```powershell
cd <skill-evals base directory>
python -m scripts.aggregate_benchmark <workspace>\iteration-N --skill-name <name>
```

(stdlib only — works with any Python 3. Without Python: reproduce the same
`benchmark.json` in `run_typescript` following `references/schemas.md` exactly:
`metadata`, `runs[]` with `configuration`, `result.pass_rate` nested under
`result`, `run_summary` with mean/stddev/min/max and `delta`, `notes`.)

Analyst pass: one session (or inline) with the prompt of
`references/analyzer.md` ("Analyzing Benchmark Results" section), given
`benchmark_data_path` and `output_path`; append its notes array to
`benchmark.json`'s `notes` (after the script's own notes).

---

## 5. Review page (human in the loop)

```powershell
python <skill-evals base>\eval-viewer\generate_review.py `
  <workspace>\iteration-N `
  --skill-name "<name>" `
  --benchmark <workspace>\iteration-N\benchmark.json `
  --static <workspace>\iteration-N\review.html
# iteration 2+: add  --previous-workspace <workspace>\iteration-(N-1)
```

Then `browser.open("file:///<workspace>/iteration-N/review.html")` — the user
acts in their own browser (logins kept); the agent only reads what comes back.
The user clicks "Submit All Reviews" → `feedback.json` downloads in their
browser → they move it into `<workspace>\iteration-N\` → the agent reads it
with `read_file`. Alternative: collect feedback per case with
`ask_user_question` and write `feedback.json` itself.

Server mode (only if the user explicitly asks for it):
`tools.process.start("python <...>\generate_review.py <workspace>\iteration-N …")`
→ `tools.process.output` → `tools.process.stop(<pid>)`. No `nohup`, no `lsof`,
no `kill`.

---

## 6. Description optimization loop (trigger evals)

1. Build the eval set: 20 queries, 8-10 should-trigger + 8-10 should-not-trigger
   (see SKILL.md §Description Optimization). Review page: fill the placeholders
   of `assets/eval_review.html` with `run_typescript` (or PowerShell), write to
   `<workspace>\eval_review_<name>.html`, `browser.open` it; the user exports
   `eval_set.json` (downloads) and moves it into the workspace. Alternative:
   `ask_user_question` per batch of queries + `write_file`.
2. For each query, `runs_per_query = 3` times:

   ```
   start_session({
     prompt: "A user sends you this message:\n\n<query>\n\nDecide whether to load the
              skill \"<name>\" (it is installed, so it is in your available skills).
              If you decide to load it, call the `skill` tool with name \"<name>\".
              Otherwise just answer.",
     placement: "new_worktree", link: "attached", title: "trigger-eval <i>"
   })
   ```

   Then `read_session(id, include_tool_calls: true)` and check whether a `skill`
   tool call with the skill's name (or a `/<name>` invocation) appears.
   Trigger rate = triggered runs / 3; triggered if rate ≥ 0.5.
3. Split the set 60% train / 40% test (deterministic shuffle, seed recorded).
4. Improver session (per iteration, ≤ 5): prompt = scores so far, history,
   current description, full SKILL.md body; ask it to return the new description
   wrapped in `<new_description>…</new_description>` (exactly one block).
5. Score each candidate description on train and test with step 2; keep
   `best_description` = best **test** score (ties → higher train score).
6. Apply `best_description` to the frontmatter with `edit`; show before/after.

If a `vibe` CLI is installed on the machine, `vibe -p` is an option for the
one-shot query runs (step 2) — never required; sessions are the default.

---

## 7. Blind comparison (optional)

One comparator session per pair of outputs, prompt = `references/comparator.md`
+ `output_a_path` / `output_b_path` (randomized A/B), `eval_prompt`,
`expectations` → writes `comparison-N.json` (schema in `references/schemas.md`).
Then one analyzer session with `references/analyzer.md` +
`comparison_result_path`, winner/loser skill paths and session ids →
`analysis.json`. Never reveal which version produced which output to the
comparator.

---

## 8. Finalize

```powershell
python -m scripts.quick_validate <skill-folder>          # Vibe frontmatter schema
Copy-Item -Recurse <skill-folder> $env:USERPROFILE\.vibe\skills\<name>   # install (or .vibe\skills\<name>\ project-local)
```

Announce the install path and `/reload` if the session doesn't see the skill.
`python -m scripts.package_skill <skill-folder>` remains available to produce a
`.skill` zip for exchange outside Vibe. Drop the final report
(`benchmark.md`, feedback, history) into the workspace; keep the running state
in the scratchpad only if it contains nothing sensitive.
