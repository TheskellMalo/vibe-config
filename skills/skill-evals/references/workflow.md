# Workflow détaillé — test cases, runs, grading, viewer

Déplacé depuis le corps du SKILL.md (divulgation progressive). Lire ce fichier quand
l'étape courante exige le détail (templates, exemples, champs exacts).

## Test cases

After the skill draft exists, come up with 2-3 realistic test prompts — the kind of
thing a real user would actually say. Share them with the user: "Here are a few test
cases I'd like to try. Do these look right, or do you want to add more?" Then run them.

Save each test case as its own folder under `evals/` in the skill directory. Don't write
assertions yet — just the prompts. You'll draft assertions while the runs are in progress.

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

Before you write the first one, read the "Test cases" section of `references/schemas.md`
and copy its templates, because the format is strict. These are plain files that you write
and read yourself, so this works the same everywhere, with no extra tooling. The layout is a
portable standard: in Vibe the cases are executed by sessions started with `start_session`
(see `references/vibe-runner.md`), and an external runner can read the very same tree later.

**If the skill already has an `evals/evals.json`** (the older format), its tests still count:
run them together with the case folders, as one set. The file belongs to the user, so never
edit, convert or delete it unless they ask; anything new or changed goes in a case folder.
The "evals.json" section of `references/schemas.md` says how the two sets combine.

## Running and evaluating test cases

This section is one continuous sequence — don't stop partway through.

Put results in `<skill-name>-workspace/` as a sibling to the skill directory (or under the
project's `.work/` folder if the skill directory is read-only). Within the workspace, organize
results by iteration (`iteration-1/`, `iteration-2/`, etc.) and within that, each test case
gets a directory with its case name. Keep the same directory names from one iteration to the
next, because the viewer matches a run to its previous output and feedback by that path.
Don't create all of this upfront — just create directories as you go.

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

Keep to this layout, because the viewer and the aggregation script both read it. A run
directory is the one that holds a run's `outputs/`, `grading.json` and `timing.json`. If you
run a configuration more than once, give each run its own inside it
(`with_skill/run-1/`, `with_skill/run-2/`, ...); `eval_metadata.json` stays where it is.

### Step 1: Spawn all runs (with-skill AND baseline) in the same turn

For each test case, start two sessions in the same turn with `start_session` — one with the
skill, one without. Launch everything at once (up to 32 sessions per turn; batch beyond that)
so it all finishes around the same time. Use `placement: "new_worktree"` so the runs never
touch your checkout, and `link: "attached"` so their results come back here. The exact prompt
templates are in `references/vibe-runner.md`; in short:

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
- **Improving an existing skill**: the old version. Before editing, snapshot the skill
  (`Copy-Item -Recurse <skill-path> <workspace>\skill-snapshot\`), then point the baseline
  session at the snapshot. Save to `old_skill/outputs/`.

Write an `eval_metadata.json` for each test case (assertions can be empty for now), directly in
the test case's directory, beside `with_skill/`. The viewer and the benchmark never look inside
the skill's `evals/` folder: this file is where they get the prompt from, and without it the
viewer shows "(No prompt found)". Write it afresh for every test case in every iteration — don't
assume it carries over from previous iterations.

```json
{
  "eval_name": "flags-negative-quantity",
  "prompt": "The user's task prompt",
  "assertions": []
}
```

`eval_name` is the case name, `prompt` is the test's prompt without the settings block, and
`assertions` lists its assertions (never the placeholder grader).

### Step 2: While runs are in progress, draft assertions

Draft quantitative assertions for each test case and explain them to the user. If a test
already has assertions (files in its `graders/` folder other than the placeholder, or
`expectations` / `assertions` in an old `evals/evals.json`), review them and explain what they
check.

Good assertions are objectively verifiable and have descriptive names — they should read
clearly in the benchmark viewer so someone glancing at the results immediately understands
what each one checks. Subjective skills (writing style, design quality) are better evaluated
qualitatively — don't force assertions onto things that need human judgment.

Once drafted, save each assertion as its own file in the case's `graders/` folder, delete the
placeholder, and put the same sentences in the `assertions` list of that test's
`eval_metadata.json`. Word each assertion about the result itself ("summary.md states a total
revenue of 693.5"), not about where this workflow saves it ("…in the outputs folder"), so that
it also holds under any external runner.

For a test you're leaving to human judgment, keep the placeholder. It is only there so an
external runner can load the case, so it isn't graded here.

Also explain to the user what they'll see in the viewer — both the qualitative outputs and the
quantitative benchmark.

### Step 3: As runs complete, capture timing data

When each run session ends, read its token usage with `get_goal` and measure the wall-clock time
yourself (`Date.now()` in `run_typescript` at start and end). Save this data immediately to
`timing.json` in the run directory:

```json
{
  "total_tokens": 84852,
  "duration_ms": 23332,
  "total_duration_seconds": 23.3
}
```

This is the only opportunity to capture this data — write each `timing.json` as its session
ends rather than trying to batch them at the end.

### Step 4: Grade, aggregate, and launch the viewer

Once all runs are done:

1. **Grade each run** — start a grader session (`start_session` or `agents.spawn`) whose prompt is
   `references/grader.md` plus the expectations and the paths (executor session id to read back
   with `read_session`, outputs dir). It evaluates each assertion against the outputs and writes
   `grading.json` in the run directory. The grading.json expectations array must use the fields
   `text`, `passed`, and `evidence` (not `name`/`met`/`details` or other variants) — the viewer
   depends on these exact field names. For assertions that can be checked programmatically,
   write and run a script rather than eyeballing it — scripts are faster, more reliable, and can
   be reused across iterations.

2. **Aggregate into benchmark** — run the aggregation script from this skill's directory
   (Python required — see the install gate in `references/install-vibe.md`; without Python, do
   the same aggregation in `run_typescript`):

   ```powershell
   python -m scripts.aggregate_benchmark <workspace>\iteration-N --skill-name <name>
   ```

   This produces `benchmark.json` and `benchmark.md` with pass_rate, time, and tokens for each
   configuration, with mean ± stddev and the delta. If generating benchmark.json manually, see
   `references/schemas.md` for the exact schema the viewer expects. Put each with_skill version
   before its baseline counterpart.

3. **Do an analyst pass** — read the benchmark data and surface patterns the aggregate stats
   might hide. See `references/analyzer.md` (the "Analyzing Benchmark Results" section) for what
   to look for — things like assertions that always pass regardless of skill (non-discriminating),
   high-variance evals (possibly flaky), and time/token tradeoffs. You can run this pass in an
   analyzer session with that prompt, or inline. Add your notes to the `notes` list in
   `benchmark.json`, after any notes the script already wrote there; don't replace those.

4. **Generate and open the viewer** — always generate the review page before evaluating outputs
   yourself, so the human sees examples ASAP. Use `--static` mode (no server) and open the file
   in the user's browser:

   ```powershell
   python <skill-evals-path>\eval-viewer\generate_review.py `
     <workspace>\iteration-N `
     --skill-name "my-skill" `
     --benchmark <workspace>\iteration-N\benchmark.json `
     --static <workspace>\iteration-N\review.html
   ```

   then `browser.open` on the `file://` URL (browser sessions and logins are kept). For
   iteration 2+, also pass `--previous-workspace <workspace>\iteration-<N-1>`.

   (Optional server mode, only if the user asks for live feedback editing: start
   `generate_review.py` without `--static` as a background process with `tools.process.start`,
   read it with `tools.process.output`, stop it with `tools.process.stop`. Never use
   `nohup`/`lsof`/`kill` — those are Unix-isms.)

   Note: please use generate_review.py to create the viewer; there's no need to write custom HTML.

5. **Tell the user** something like: "I've opened the results in your browser. There are two
   tabs — 'Outputs' lets you click through each test case and leave feedback, 'Benchmark' shows
   the quantitative comparison. When you're done, come back here and let me know."

### What the user sees in the viewer

The "Outputs" tab shows one test case at a time:

- **Prompt**: the task that was given
- **Output**: the files the skill produced, rendered inline where possible
- **Previous Output** (iteration 2+): collapsed section showing last iteration's output
- **Formal Grades** (if grading was run): collapsed section showing assertion pass/fail
- **Feedback**: a textbox that auto-saves as they type
- **Previous Feedback** (iteration 2+): their comments from last time, shown below the textbox

The "Benchmark" tab shows the stats summary: pass rates, timing, and token usage for each
configuration, with per-eval breakdowns and analyst observations.

Navigation is via prev/next buttons or arrow keys. In `--static` mode, when done the user clicks
"Submit All Reviews" which downloads a `feedback.json` file in their browser.

### Step 5: Read the feedback

When the user tells you they're done, get `feedback.json`: either they move the downloaded file
into the workspace directory (then read it with `read_file`), or you collect the feedback per
case with `ask_user_question` and write the file yourself with `write_file`:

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

Empty feedback means the user thought it was fine. Focus your improvements on the test cases
where the user had specific complaints.
