# Why the one-shot runner scripts are not shipped (and what replaces them)

The original skill shipped three Python drivers that only work inside the
original harness. They are **deliberately not copied** into this Vibe version:

| Original script | Why it cannot run on Vibe | Vibe replacement |
|---|---|---|
| `scripts/run_eval.py` | Shells out to the `claude` binary (`claude -p … --output-format stream-json`), writes a temporary command file into `.claude/commands/`, walks up looking for a `.claude/` root, strips the `CLAUDECODE` env var, and parallelizes with `ProcessPoolExecutor` | One `start_session` per query (≤ 32 per turn, `placement: "new_worktree"`); triggering is detected by reading the session back with `read_session` and looking for the `skill` tool call — see `references/vibe-runner.md` §6 |
| `scripts/improve_description.py` | Calls `claude -p` on stdin as a subprocess to propose a new description | An "improver" `start_session` that receives scores + history + SKILL.md and returns a `<new_description>…</new_description>` block — `references/vibe-runner.md` §6 |
| `scripts/run_loop.py` | Orchestrates the two above, opens a report with `webbrowser.open`, uses `tempfile` | The loop itself, driven inline by the agent (consent via `ask_user_question`, viewer via `--static` + `browser.open`, report in the workspace) — `references/vibe-runner.md` |

If a `vibe` CLI happens to be installed on the machine, `vibe -p` is an option
for the one-shot query runs; it is **never required** — sessions are the default
runner.

What **is** shipped and still runs as-is (Python 3; `aggregate_benchmark.py`
and `generate_report.py` are stdlib-only, the others need PyYAML):

- `scripts/aggregate_benchmark.py` — `python -m scripts.aggregate_benchmark <workspace>\iteration-N --skill-name <name>` → `benchmark.json` + `benchmark.md`
- `scripts/generate_report.py` — HTML report helper used by the viewer tooling
- `scripts/quick_validate.py` — **patched** for the Vibe frontmatter schema: `ALLOWED_PROPERTIES = {'name', 'description', 'user-invocable', 'license'}`, name must match `^[a-z0-9]+(-[a-z0-9]+)*$`, description 1–1024 chars, `user-invocable` must be a boolean
- `scripts/package_skill.py` — optional `.skill` zip for exchange outside Vibe (native install is a folder copy into `~/.vibe/skills/<name>/`)
- `scripts/utils.py` — `parse_skill_md` helper
- `eval-viewer/generate_review.py` + `eval-viewer/viewer.html` — used **only** in `--static` mode, opened with `browser.open` (server mode, if ever wanted, goes through `tools.process.start/output/stop` — the script's `lsof`/`webbrowser` code path only triggers in server mode and is not used)
- `assets/eval_review.html` — trigger-eval set review page, opened with `browser.open`; the exported `eval_set.json` is moved by the user into the workspace

**Python install gate** (this machine has no Python by default):

```powershell
winget install -e --id Python.Python.3.12
python -m pip install pyyaml
```

Without Python, the same steps run manually: aggregation and validation in
`run_typescript` (schemas in `references/schemas.md`), file operations in
PowerShell, viewer skipped in favor of `benchmark.md` + the outputs directly.
