---
name: skill-evals
description: Run, grade, benchmark and iterate on Vibe skills' evals: write test cases under evals/, execute them in parallel Vibe sessions (with/without the skill), grade assertions, aggregate benchmark.json, review results in a static HTML viewer opened with browser.open, and optimize a skill's description from trigger evals. Use together with vibe:skill-creator (skill authoring) whenever the user wants to test, benchmark or improve an existing skill's performance or triggering.
user-invocable: true
license: Apache-2.0
---

> **Vibe note:** this skill runs on Mistral Vibe (Windows). Tools available: `bash` (PowerShell / git-bash), `read_file` / `write_file` / `edit`, `run_typescript`, `browser.open`, connectors `connector_gmail` / `connector_google_calendar` / `connector_google_drive_mcp` / `connector_web_search`, `agents.spawn`, `start_session`, `ask_user_question`, `unified_harness_scratchpad`. Golden rule: the agent never pays, never calls and never uploads a file by itself — the user acts in their own browser (`browser.open`, logins kept) while the agent reads the page; `ask_user_question` for every consent. Scripts and assets referenced below live under `scripts/`, `eval-viewer/`, `references/`, `assets/` relative to this skill's directory (Vibe reports the skill's base directory when it loads; from `bash`, use absolute paths or `cd` into it first).

# Skill Evals

Test, benchmark and iterate on Vibe skills: run eval cases, grade them, compare with a baseline, review results with the user, improve the skill, and optimize its `description` so it triggers (and stays out of the way) at the right times.

**Pairing with `vibe:skill-creator`:** creating or rewriting a skill from scratch (intent capture, interview, SKILL.md authoring, frontmatter, packaging) is covered by the built-in `vibe:skill-creator`. This skill covers everything *after* the draft exists: evals, benchmarking, blind comparison and description optimization. If the user wants to create a skill, load `vibe:skill-creator` first; come here for the measure-and-improve loop.

At a high level, the loop goes like this:

- Decide what the skill should do and roughly how it should do it (with `vibe:skill-creator`)
- Write a draft of the skill
- Create a few test cases and run them in Vibe sessions with the skill loaded
- Help the user evaluate the results both qualitatively and quantitatively
  - While the runs happen, draft some quantitative evals if there aren't any (if there are some, you can either use as is or modify if you feel something needs to change about them). Then explain them to the user (or if they already existed, explain the ones that already exist)
  - Use the `eval-viewer/generate_review.py` script in `--static` mode, opened with `browser.open`, to show the user the results for them to look at, and also let them look at the quantitative metrics
- Rewrite the skill based on feedback from the user's evaluation of the results (and also if there are any glaring flaws that become apparent from the quantitative benchmarks)
- Repeat until you're satisfied
- Expand the test set and try again at larger scale

Your job when using this skill is to figure out where the user is in this process and then jump in and help them progress through these stages. So for instance, maybe they're like "I want to make a skill for X" — point them to `vibe:skill-creator`. Or maybe they already have a draft: go straight to the eval/iterate part of the loop. Of course, stay flexible — if the user says "I don't need a bunch of evaluations, just vibe with me", do that instead.

Then after the skill is done (order is flexible), you can also run the description optimizer to improve the triggering of the skill (details below and in `references/vibe-runner.md`).

Cool? Cool.

## Communicating with the user

This skill is liable to be used by people across a wide range of familiarity with coding jargon. Pay attention to context cues to understand how to phrase your communication! In the default case, just to give you some idea:

- "evaluation" and "benchmark" are borderline, but OK
- for "JSON" and "assertion" you want to see serious cues from the user that they know what those things are before using them without explaining them

It's OK to briefly explain terms if you're in doubt, and feel free to clarify terms with a short definition if you're unsure whether the user will get it.

---

## Guardrails (always apply)

- **Consent before any run.** Evals are real model runs — they cost time and tokens. Before spawning a batch, recap in one message what will run (how many cases × configurations × runs, where outputs go, which model), then get an explicit OK via `ask_user_question`. Never launch a large batch unasked.
- **Duplicate detection.** Before starting a run, check the target run directory (`<workspace>\iteration-N\<case>\<config>\`). If `outputs/`, `grading.json` or `timing.json` already exist there, do not rerun — report the existing results. Keep case names and directory paths stable across iterations: the viewer matches a run to its previous output and feedback by that exact path.
- **Budget limits.** At most 32 `start_session` calls per turn — batch beyond that in successive turns. Default `runs_per_configuration`: 1 while iterating, 3 for a final benchmark. Stop when the user-set budget (number of runs, sessions or wall-clock time) is reached, and say so.
- **No sensitive data persisted outside the conversation.** Never write credentials, PII or health data into workspace files, eval outputs or the scratchpad (`unified_harness_scratchpad` is for intermediate state only — never health data). The user's `evals/` folder and any legacy `evals/evals.json` belong to the user: never edit, convert or delete them unless they explicitly ask.
- **PHI / prescriptions.** If the skill under test touches prescriptions or health data: nothing goes into files or the scratchpad, no medication names in web searches, the consent message lists each datum that will be shared, and stop immediately if a third party (e.g. a pharmacy) refuses AI processing.
- **AI identity disclosure.** Any script, email or call script an eval produces must disclose that it comes from "your AI assistant". The test sessions themselves are AI agents — say so when relevant.

---

## Test cases

After the skill draft exists, come up with 2-3 realistic test prompts — the kind of thing a real user would actually say. Share them with the user: [you don't have to use this exact language] "Here are a few test cases I'd like to try. Do these look right, or do you want to add more?" Then run them.

Save each test case as its own folder under `evals/` in the skill directory. Don't write assertions yet — just the prompts. You'll draft assertions in the next step while the runs are in progress.

```
my-skill/
├── SKILL.md
└── evals/
    └── flags-negative-quantity/   # the case name: lowercase-with-hyphens, says what's being tested
        ├── prompt.md              # run settings, then the user's task prompt
        ├── case.yaml              # the name, and what a good result looks like
        ├── graders/               # one file per assertion; a placeholder until Step 2
        └── files/                 # input files, only if the test needs any
```

Before you write the first one, read the "Test cases" section of `references/schemas.md` and copy its templates, because the format is strict. These are plain files that you write and read yourself, so this works the same everywhere, with no extra tooling. The layout is a portable standard: in Vibe the cases are executed by sessions started with `start_session` (see `references/vibe-runner.md`), and an external runner can read the very same tree later.

**If the skill already has an `evals/evals.json`** (the older format), its tests still count: run them together with the case folders, as one set. The file belongs to the user, so never edit, convert or delete it unless they ask; anything new or changed goes in a case folder. The "evals.json" section of `references/schemas.md` says how the two sets combine.

## Running and evaluating test cases

This section is one continuous sequence — don't stop partway through. Do NOT use any other testing skill; this one is `/skill-evals`.

Put results in `<skill-name>-workspace/` as a sibling to the skill directory (or under the project's `.work/` folder if the skill directory is read-only). Within the workspace, organize results by iteration (`iteration-1/`, `iteration-2/`, etc.) and within that, each test case gets a directory with its case name. Keep the same directory names from one iteration to the next, because the viewer matches a run to its previous output and feedback by that path. Don't create all of this upfront — just create directories as you go.

```
<skill-name>-workspace/
└── iteration-1/
    ├── flags-negative-quantity/  # one directory per test case
    │   ├── eval_metadata.json    # the viewer takes the prompt from here
    │   ├── with_skill/           # a configuration; with one run, also the run directory
    │   │   ├── outputs/          # the files the run produced
    │   │   ├── grading.json
    │   │   └── timing.json
    │   └── without_skill/        # the baseline (or old_skill/), with the same contents
    ├── handles-empty-file/
    ├── benchmark.json
    └── benchmark.md
```

Keep to this layout, because the viewer and the aggregation script both read it. A run directory is the one that holds a run's `outputs/`, `grading.json` and `timing.json`. If you run a configuration more than once, give each run its own inside it (`with_skill/run-1/`, `with_skill/run-2/`, ...); `eval_metadata.json` stays where it is.

### Step 1: Spawn all runs (with-skill AND baseline) in the same turn

For each test case, start two sessions in the same turn with `start_session` — one with the skill, one without. This is important: don't start the with-skill runs first and then come back for baselines later. Launch everything at once (up to 32 sessions per turn; batch beyond that) so it all finishes around the same time. Use `placement: "new_worktree"` so the runs never touch your checkout, and `link: "attached"` so their results come back here. The exact prompt templates are in `references/vibe-runner.md`; in short:

**With-skill run:**

```
Execute this task:
- Skill path: <path-to-skill>  (load it with the `skill` tool / /<name>)
- Task: <eval prompt>
- Input files: <full paths of the test's input files, or "none">
- Save outputs to: <workspace>\iteration-<N>\<case-name>\with_skill\outputs\
- Outputs to save: <what the user cares about — e.g., "the .docx file", "the final CSV">
```

**Baseline run** (same prompt, but the baseline depends on context):
- **Creating a new skill**: no skill at all. Same prompt, no skill path, save to `without_skill/outputs/`.
- **Improving an existing skill**: the old version. Before editing, snapshot the skill (`Copy-Item -Recurse <skill-path> <workspace>\skill-snapshot\`), then point the baseline session at the snapshot. Save to `old_skill/outputs/`.

Write an `eval_metadata.json` for each test case (assertions can be empty for now), directly in the test case's directory, beside `with_skill/`. The viewer and the benchmark never look inside the skill's `evals/` folder: this file is where they get the prompt from, and without it the viewer shows "(No prompt found)". Write it afresh for every test case in every iteration — don't assume it carries over from previous iterations.

```json
{
  "eval_name": "flags-negative-quantity",
  "prompt": "The user's task prompt",
  "assertions": []
}
```

`eval_name` is the case name, `prompt` is the test's prompt without the settings block, and `assertions` lists its assertions (never the placeholder grader).

### Step 2: While runs are in progress, draft assertions

Don't just wait for the runs to finish — you can use this time productively. Draft quantitative assertions for each test case and explain them to the user. If a test already has assertions (files in its `graders/` folder other than the placeholder, or `expectations` / `assertions` in an old `evals/evals.json`), review them and explain what they check.

Good assertions are objectively verifiable and have descriptive names — they should read clearly in the benchmark viewer so someone glancing at the results immediately understands what each one checks. Subjective skills (writing style, design quality) are better evaluated qualitatively — don't force assertions onto things that need human judgment.

Once drafted, save each assertion as its own file in the case's `graders/` folder, delete the placeholder, and put the same sentences in the `assertions` list of that test's `eval_metadata.json`. Word each assertion about the result itself ("summary.md states a total revenue of 693.5"), not about where this workflow saves it ("…in the outputs folder"), so that it also holds under any external runner.

For a test you're leaving to human judgment, keep the placeholder. It is only there so an external runner can load the case, so it isn't graded here.

Also explain to the user what they'll see in the viewer — both the qualitative outputs and the quantitative benchmark.

### Step 3: As runs complete, capture timing data

When each run session ends, read its token usage with `get_goal` and measure the wall-clock time yourself (`Date.now()` in `run_typescript` at start and end). Save this data immediately to `timing.json` in the run directory:

```json
{
  "total_tokens": 84852,
  "duration_ms": 23332,
  "total_duration_seconds": 23.3
}
```

This is the only opportunity to capture this data — write each `timing.json` as its session ends rather than trying to batch them at the end.

### Step 4: Grade, aggregate, and launch the viewer

Once all runs are done:

1. **Grade each run** — start a grader session (`start_session` or `agents.spawn`) whose prompt is `references/grader.md` plus the expectations and the paths (executor session id to read back with `read_session`, outputs dir). It evaluates each assertion against the outputs and writes `grading.json` in the run directory. The grading.json expectations array must use the fields `text`, `passed`, and `evidence` (not `name`/`met`/`details` or other variants) — the viewer depends on these exact field names. For assertions that can be checked programmatically, write and run a script rather than eyeballing it — scripts are faster, more reliable, and can be reused across iterations.

2. **Aggregate into benchmark** — run the aggregation script from this skill's directory (Python required — see the install gate in "Vibe Desktop (Windows)" below; without Python, do the same aggregation in `run_typescript`):
   ```powershell
   python -m scripts.aggregate_benchmark <workspace>\iteration-N --skill-name <name>
   ```
   This produces `benchmark.json` and `benchmark.md` with pass_rate, time, and tokens for each configuration, with mean ± stddev and the delta. If generating benchmark.json manually, see `references/schemas.md` for the exact schema the viewer expects.
Put each with_skill version before its baseline counterpart.

3. **Do an analyst pass** — read the benchmark data and surface patterns the aggregate stats might hide. See `references/analyzer.md` (the "Analyzing Benchmark Results" section) for what to look for — things like assertions that always pass regardless of skill (non-discriminating), high-variance evals (possibly flaky), and time/token tradeoffs. You can run this pass in an analyzer session with that prompt, or inline. Add your notes to the `notes` list in `benchmark.json`, after any notes the script already wrote there; don't replace those.

4. **Generate and open the viewer** — always generate the review page before evaluating outputs yourself, so the human sees examples ASAP. Use `--static` mode (no server) and open the file in the user's browser:
   ```powershell
   python <skill-evals-path>\eval-viewer\generate_review.py `
     <workspace>\iteration-N `
     --skill-name "my-skill" `
     --benchmark <workspace>\iteration-N\benchmark.json `
     --static <workspace>\iteration-N\review.html
   ```
   then `browser.open` on the `file://` URL (browser sessions and logins are kept). For iteration 2+, also pass `--previous-workspace <workspace>\iteration-<N-1>`.

   (Optional server mode, only if the user asks for live feedback editing: start `generate_review.py` without `--static` as a background process with `tools.process.start`, read it with `tools.process.output`, stop it with `tools.process.stop`. Never use `nohup`/`lsof`/`kill` — those are Unix-isms.)

Note: please use generate_review.py to create the viewer; there's no need to write custom HTML.

5. **Tell the user** something like: "I've opened the results in your browser. There are two tabs — 'Outputs' lets you click through each test case and leave feedback, 'Benchmark' shows the quantitative comparison. When you're done, come back here and let me know."

### What the user sees in the viewer

The "Outputs" tab shows one test case at a time:
- **Prompt**: the task that was given
- **Output**: the files the skill produced, rendered inline where possible
- **Previous Output** (iteration 2+): collapsed section showing last iteration's output
- **Formal Grades** (if grading was run): collapsed section showing assertion pass/fail
- **Feedback**: a textbox that auto-saves as they type
- **Previous Feedback** (iteration 2+): their comments from last time, shown below the textbox

The "Benchmark" tab shows the stats summary: pass rates, timing, and token usage for each configuration, with per-eval breakdowns and analyst observations.

Navigation is via prev/next buttons or arrow keys. In `--static` mode, when done the user clicks "Submit All Reviews" which downloads a `feedback.json` file in their browser.

### Step 5: Read the feedback

When the user tells you they're done, get `feedback.json`: either they move the downloaded file into the workspace directory (then read it with `read_file`), or you collect the feedback per case with `ask_user_question` and write the file yourself with `write_file`:

```json
{
  "reviews": [
    {"run_id": "flags-negative-quantity-with_skill", "feedback": "the chart is missing axis labels", "timestamp": "..."},
    {"run_id": "handles-empty-file-with_skill", "feedback": "", "timestamp": "..."},
    {"run_id": "csv-summary-2-with_skill", "feedback": "perfect, love this", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback means the user thought it was fine. Focus your improvements on the test cases where the user had specific complaints.

---

## Improving the skill

This is the heart of the loop. You've run the test cases, the user has reviewed the results, and now you need to make the skill better based on their feedback.

### How to think about improvements

1. **Generalize from the feedback.** The big picture thing that's happening here is that we're trying to create skills that can be used a million times across many different prompts. Here you and the user are iterating on only a few examples over and over again because it helps move faster. The user knows these examples in and out and it's quick for them to assess new outputs. But if the skill you and the user are codeveloping works only for those examples, it's useless. Rather than put in fiddly overfitty changes, or oppressively constrictive MUSTs, if there's some stubborn issue, you might try branching out and using different metaphors, or recommending different patterns of working. It's relatively cheap to try and maybe you'll land on something great.

2. **Keep the prompt lean.** Remove things that aren't pulling their weight. Make sure to read the transcripts (read the run sessions back with `read_session`), not just the final outputs — if it looks like the skill is making the model waste a bunch of time doing things that are unproductive, you can try getting rid of the parts of the skill that are making it do that and seeing what happens.

3. **Explain the why.** Try hard to explain the **why** behind everything you're asking the model to do. Today's LLMs are *smart*. They have good theory of mind and when given a good harness can go beyond rote instructions and really make things happen. Even if the feedback from the user is terse or frustrated, try to actually understand the task and why the user wrote what they wrote, and what they actually wrote, and then transmit this understanding into the instructions. If you find yourself writing ALWAYS or NEVER in all caps, or using super rigid structures, that's a yellow flag — if possible, reframe and explain the reasoning so that the model understands why the thing you're asking for is important. That's a more humane, powerful, and effective approach.

4. **Look for repeated work across test cases.** Read the transcripts from the test runs and notice if the sessions all independently wrote similar helper scripts or took the same multi-step approach to something. If all 3 test cases resulted in the session writing a `create_docx.py` or a `build_chart.py`, that's a strong signal the skill should bundle that script. Write it once, put it in `scripts/`, and tell the skill to use it. This saves every future invocation from reinventing the wheel.

This task is pretty important and your thinking time is not the blocker; take your time and really mull things over. I'd suggest writing a draft revision and then looking at it anew and making improvements. Really do your best to get into the head of the user and understand what they want and need.

### The iteration loop

After improving the skill:

1. Apply your improvements to the skill
2. Rerun all test cases into a new `iteration-<N+1>/` directory, including baseline runs. If you're creating a new skill, the baseline is always `without_skill` (no skill) — that stays the same across iterations. If you're improving an existing skill, use your judgment on what makes sense as the baseline: the original version the user came in with, or the previous iteration.
3. Generate the reviewer with `--previous-workspace` pointing at the previous iteration and open it with `browser.open`
4. Wait for the user to review and tell you they're done
5. Read the new feedback, improve again, repeat

Keep going until:
- The user says they're happy
- The feedback is all empty (everything looks good)
- You're not making meaningful progress

---

## Advanced: Blind comparison

For situations where you want a more rigorous comparison between two versions of a skill (e.g., the user asks "is the new version actually better?"), there's a blind comparison system. Read `references/comparator.md` and `references/analyzer.md` for the details. The basic idea is: give two outputs to an independent session without telling it which is which, and let it judge quality. Then analyze why the winner won.

This is optional, requires sessions, and most users won't need it. The human review loop is usually sufficient.

---

## Description Optimization

The `description` field in SKILL.md frontmatter is the primary mechanism that determines whether the agent invokes a skill. After creating or improving a skill, offer to optimize the description for better triggering accuracy.

### Step 1: Generate trigger eval queries

Create 20 eval queries — a mix of should-trigger and should-not-trigger. Save as JSON:

```json
[
  {"query": "the user prompt", "should_trigger": true},
  {"query": "another prompt", "should_trigger": false}
]
```

The queries must be realistic and something a Vibe user would actually type. Not abstract requests, but requests that are concrete and specific and have a good amount of detail. For instance, file paths, personal context about the user's job or situation, column names and values, company names, URLs. A little bit of backstory. Some might be in lowercase or contain abbreviations or typos or casual speech. Use a mix of different lengths, and focus on edge cases rather than making them clear-cut (the user will get a chance to sign off on them).

Bad: `"Format this data"`, `"Extract text from PDF"`, `"Create a chart"`

Good: `"ok so my boss just sent me this xlsx file (its in my downloads, called something like 'Q4 sales final FINAL v2.xlsx') and she wants me to add a column that shows the profit margin as a percentage. The revenue is in column C and costs are in column D i think"`

For the **should-trigger** queries (8-10), think about coverage. You want different phrasings of the same intent — some formal, some casual. Include cases where the user doesn't explicitly name the skill or file type but clearly needs it. Throw in some uncommon use cases and cases where this skill competes with another but should win.

For the **should-not-trigger** queries (8-10), the most valuable ones are the near-misses — queries that share keywords or concepts with the skill but actually need something different. Think adjacent domains, ambiguous phrasing where a naive keyword match would trigger but shouldn't, and cases where the query touches on something the skill does but in a context where another tool is more appropriate.

The key thing to avoid: don't make should-not-trigger queries obviously irrelevant. "Write a fibonacci function" as a negative test for a PDF skill is too easy — it doesn't test anything. The negative cases should be genuinely tricky.

### Step 2: Review with user

Present the eval set to the user for review using the HTML template:

1. Read the template from `assets/eval_review.html`
2. Replace the placeholders (with `run_typescript` or PowerShell — no hand editing of big JSON):
   - `__EVAL_DATA_PLACEHOLDER__` → the JSON array of eval items (no quotes around it — it's a JS variable assignment)
   - `__SKILL_NAME_PLACEHOLDER__` → the skill's name
   - `__SKILL_DESCRIPTION_PLACEHOLDER__` → the skill's current description
3. Write the result into the workspace (e.g. `<workspace>\eval_review_<skill-name>.html` — not a temp dir) and open it with `browser.open`
4. The user can edit queries, toggle should-trigger, add/remove entries, then click "Export Eval Set"
5. The file downloads to the browser's Downloads folder as `eval_set.json` — ask the user to move it into the workspace (or tell you its path), then read it with `read_file`

This step matters — bad eval queries lead to bad descriptions. Alternative without any HTML: present the 20 queries with `ask_user_question` and write `eval_set.json` directly with `write_file`.

### Step 3: Run the optimization loop

Tell the user: "This will take some time — each query is a real model run. I'll iterate and report scores as I go." Get explicit consent first (see Guardrails), then run the loop described in `references/vibe-runner.md`:

- Split the eval set into 60% train and 40% held-out test.
- For each query, start a session with the skill available (the skill is installed under `~/.vibe/skills/`, so a session sees it in its available skills) and run the query 3 times to get a reliable trigger rate; read the session back with `read_session` and detect whether the `skill` tool (or `/<name>`) was invoked. A trigger rate ≥ 0.5 counts as triggered.
- Run an "improver" session that receives the scores and history and returns a `<new_description>` block; evaluate each new description on both train and test, iterating up to 5 times.
- Select `best_description` by **test** score rather than train score to avoid overfitting.
- If a `vibe` CLI is installed on the machine, `vibe -p` is an option for the one-shot runs; it is never required.

While the loop runs, give the user periodic updates: which iteration it's on and what the scores look like.

### How skill triggering works

Understanding the triggering mechanism helps design better eval queries. Skills appear in the agent's list of available skills with their name + description, and the agent decides whether to consult a skill based on that description. The important thing to know is that the agent only consults skills for tasks it can't easily handle on its own — simple, one-step queries like "read this PDF" may not trigger a skill even if the description matches perfectly, because the agent can handle them directly with basic tools. Complex, multi-step, or specialized queries reliably trigger skills when the description matches.

This means your eval queries should be substantive enough that the agent would actually benefit from consulting a skill. Simple queries like "read file X" are poor test cases — they won't trigger skills regardless of description quality.

### Step 4: Apply the result

Take `best_description` and update the skill's SKILL.md frontmatter with `edit`. Show the user before/after and report the scores.

---

## Installing and updating a skill (Vibe)

There is no file-presentation tool here, so install = copy the folder:

- **Install**: `Copy-Item -Recurse <skill-folder> $env:USERPROFILE\.vibe\skills\<name>` (global) or into the project's `.vibe\skills\<name>\`. Announce the path, and mention `/reload` if the current session doesn't see the skill yet.
- **Preserve the original name** when updating: the directory name and the `name` frontmatter field stay unchanged.
- **Copy to a writable location before editing.** The installed skill path may be read-only. `Copy-Item -Recurse` it into the workspace, edit the copy, then copy back only after the user reviewed the evals. Until the user confirms, say that the change is not yet installed.
- **Exchange option**: `python -m scripts.package_skill <path-to-skill-folder>` still produces a `.skill` zip for sharing outside Vibe; native install remains the folder copy above.
- **Validate before installing**: `python -m scripts.quick_validate <skill-folder>` (patched for the Vibe frontmatter: `name`, `description`, `user-invocable`, `license` only).

---

## Vibe Desktop (Windows) specifics

- **Python install gate** (needed for `scripts/*.py` and `eval-viewer/generate_review.py`; `aggregate_benchmark.py` and `generate_report.py` are stdlib-only, the others need PyYAML):
  ```powershell
  winget install -e --id Python.Python.3.12
  python -m pip install pyyaml
  ```
  Without Python, use the manual equivalents described inline above: aggregation and validation in `run_typescript` (sandbox TS with `tools.file_system.*`), file ops in PowerShell, viewer skipped in favor of reading `benchmark.md` and the outputs directly.
- **Viewer**: always `--static` + `browser.open` on the `file://` URL. Server mode only via `tools.process.start` / `tools.process.output` / `tools.process.stop` if the user explicitly wants it.
- **Paths**: no `/tmp`, no `~/Downloads` assumptions — use the `<skill-name>-workspace/` next to the skill (or the project `.work/`), absolute Windows paths, `write_file` for generated files, and `unified_harness_scratchpad` for intermediate state that must survive across turns. `Copy-Item -Recurse` instead of `cp -r`; `browser.open` instead of `open`.
- **Parallelism**: `start_session` in the same turn (≤ 32, `placement: "new_worktree"`, `link: "attached"`) or `agents.spawn`; there is no process-pool executor — sessions are the workers.
- **Metrics**: `get_goal` at the end of each session + `Date.now()` deltas → `timing.json` (schema in `references/schemas.md`).
- **Step tracking**: use the `todo` tool (`action: "write"`) so nothing is forgotten.
- **MCPs / research**: check the configured MCP servers and connectors; parallel research via `agents.spawn` / `start_session`.

---

## Reference files

The `references/` directory holds the documentation and session prompt templates:

- `references/schemas.md` — File formats: test case folders, the older evals.json, grading.json, timing.json, benchmark.json, comparison.json, analysis.json, history.json
- `references/grader.md` — Prompt template for the grader session (evaluates assertions against outputs)
- `references/comparator.md` — Prompt template for blind A/B comparison between two outputs
- `references/analyzer.md` — Prompt template for post-hoc analysis and for "Analyzing Benchmark Results"
- `references/vibe-runner.md` — The Vibe runner recipe: exact session prompts (executor / grader / improver / trigger-eval), workspace layout, metrics capture, limits

The `scripts/` directory holds the runnable helpers:

- `scripts/aggregate_benchmark.py` — Builds `benchmark.json` / `benchmark.md` from an iteration directory (stdlib only)
- `scripts/generate_report.py` — HTML report generation used by the viewer tooling (stdlib only)
- `scripts/quick_validate.py` — Validates a skill's frontmatter (Vibe schema, patched) — needs PyYAML
- `scripts/package_skill.py` — Optional `.skill` zip for exchange outside Vibe
- `scripts/utils.py` — Shared parsing helpers
- `scripts/run_evals.md` — Why the original one-shot runner scripts are not shipped and what replaces them in Vibe

The `eval-viewer/` directory holds the review page generator (`generate_review.py`, used in `--static` mode) and `viewer.html`. The `assets/` directory holds `eval_review.html`, the template for reviewing trigger-eval query sets.

---

Repeating one more time the core loop here for emphasis:

- Figure out what the skill is about (with `vibe:skill-creator` for authoring)
- Draft or edit the skill
- Run the test prompts in sessions with the skill loaded
- With the user, evaluate the outputs:
  - Create benchmark.json and run `eval-viewer/generate_review.py --static …` + `browser.open` to help the user review them
  - Run quantitative evals
- Repeat until you and the user are satisfied
- Optimize the description from trigger evals, validate the frontmatter, install the skill folder

Please add steps to your `todo` list to make sure you don't forget. In particular, put "Create test cases and generate the eval viewer (`generate_review.py --static` + `browser.open`) so the human can review them" in your `todo` list to make sure it happens.

Good luck!
