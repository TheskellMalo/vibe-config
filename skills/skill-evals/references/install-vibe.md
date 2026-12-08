# Install, validation et spécificités Vibe Desktop (Windows) — détail

Déplacé depuis le corps du SKILL.md.

## Installing and updating a skill (Vibe)

There is no file-presentation tool here, so install = copy the folder:

- **Install**: `Copy-Item -Recurse <skill-folder> $env:USERPROFILE\.vibe\skills\<name>` (global)
  or into the project's `.vibe\skills\<name>\`. Announce the path, and mention `/reload` if the
  current session doesn't see the skill yet.
- **Preserve the original name** when updating: the directory name and the `name` frontmatter
  field stay unchanged.
- **Copy to a writable location before editing.** The installed skill path may be read-only.
  `Copy-Item -Recurse` it into the workspace, edit the copy, then copy back only after the user
  reviewed the evals. Until the user confirms, say that the change is not yet installed.
- **Exchange option**: `python -m scripts.package_skill <path-to-skill-folder>` still produces a
  `.skill` zip for sharing outside Vibe; native install remains the folder copy above.
- **Validate before installing**: `python -m scripts.quick_validate <skill-folder>` (patched for
  the Vibe frontmatter: `name`, `description`, `user-invocable`, `license` only).

## Vibe Desktop (Windows) specifics

- **Python install gate** (needed for `scripts/*.py` and `eval-viewer/generate_review.py`;
  `aggregate_benchmark.py` and `generate_report.py` are stdlib-only, the others need PyYAML):

  ```powershell
  winget install -e --id Python.Python.3.12
  python -m pip install pyyaml
  ```

  Without Python, use the manual equivalents: aggregation and validation in `run_typescript`
  (sandbox TS with `tools.file_system.*`), file ops in PowerShell, viewer skipped in favor of
  reading `benchmark.md` and the outputs directly.

- **Viewer**: always `--static` + `browser.open` on the `file://` URL. Server mode only via
  `tools.process.start` / `tools.process.output` / `tools.process.stop` if the user explicitly
  wants it.

- **Paths**: no `/tmp`, no `~/Downloads` assumptions — use the `<skill-name>-workspace/` next to
  the skill (or the project `.work/`), absolute Windows paths, `write_file` for generated files,
  and `unified_harness_scratchpad` for intermediate state that must survive across turns.
  `Copy-Item -Recurse` instead of `cp -r`; `browser.open` instead of `open`.

- **Parallelism**: `start_session` in the same turn (≤ 32, `placement: "new_worktree"`,
  `link: "attached"`) or `agents.spawn`; there is no process-pool executor — sessions are the
  workers.

- **Metrics**: `get_goal` at the end of each session + `Date.now()` deltas → `timing.json`
  (schema in `references/schemas.md`).

- **Step tracking**: use the `todo` tool (`action: "write"`) so nothing is forgotten.

- **MCPs / research**: check the configured MCP servers and connectors; parallel research via
  `agents.spawn` / `start_session`.
