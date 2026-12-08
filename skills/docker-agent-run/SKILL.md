---
name: docker-agent-run
description: Use when running a Docker Agent with `docker agent run` — e.g. "run my agent", "make my agent auto-approve tool calls", "run this agent safely", "why can't my agent see my API key". Covers `--safety` (strict/balanced/restricted/autonomous), `--yolo`, `--sandbox` + network allowlist, `--worktree`, `docker agent alias`, `docker agent doctor`.
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`, `scripts/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Requires the docker-agent CLI plugin (Docker Desktop 4.63+, or standalone via Homebrew/GitHub releases). Sandbox mode (`--sandbox`) additionally requires the `sbx` CLI. Verified against docker-agent as shipped with Docker CLI 29.7.2.

# Docker Agent: Running and Operating Agents

## Overview
Operational side of Docker Agent: invoking `docker agent run` against a local config, alias, or registry reference; choosing tool-call autonomy (`--safety`/`--yolo`); isolating in a sandbox VM (`--sandbox`); aliases, worktrees, and diagnosing failures (`docker agent doctor`). Assumes `agent.yaml` exists — see `docker-agent-config`.

## When to use / not use
- Use for interactive/headless (`--exec`) runs, safety/approval choice, `--sandbox` isolation and its network policy, `docker agent alias`, `--worktree`, `docker agent doctor`.
- Not for: standalone `sbx run/create/...` (`docker-sandboxes-lifecycle`), `sbx policy`/`sbx secret` (`docker-sandboxes-network-credentials`), authoring `agent.yaml` (`docker-agent-config`), serving/sharing/eval (`docker-agent-deploy`). If the CLI is unclear, establish whether the user means Docker Agent or standalone `sbx` first.

## Core guidance (condensed — details: `references/run-workflows.md`, `references/safety-and-sandbox.md`)
- **Safety modes:** `strict` (ask every call), `balanced` (auto-approve safe, ask rest), `restricted` (auto-approve safe, **deny** rest — for unattended/CI), `autonomous`/`--yolo` (approve all). **Never default an unattended run (cron, CI, server endpoint) to `autonomous`/`--yolo`** — use `restricted` so an unexpected tool call fails closed; reserve `autonomous` for sandboxed/trusted interactive sessions. Bake a default into an alias; explicit CLI flags override the alias.
- **Sandbox:** `--sandbox` runs the agent in an `sbx` microVM; the network proxy is **default-deny** (provider, `models.dev`, inferred hosts only) — add permanent entries with `docker agent sandbox allow <host>`; a local stdio MCP server runs as a **host process outside the VM** (trusted integration). Prefer `runtime: {sandbox: true}` in `agent.yaml`; sandboxes persist across runs.
- **Aliases/worktrees:** `docker agent alias add NAME REF [--safety ...]`; local discovery order is `docker-agent.yaml`/`.yml`/`.hcl` then the `default` alias. `--worktree` (`-w`) isolates edits in a fresh git worktree (interactive clean worktrees auto-remove; `--exec` never auto-cleans); not combinable with `--remote`/`--sandbox`; resume with `--session -1`.
- **Troubleshooting:** run `docker agent doctor ./agent.yaml` before touching the YAML (credentials/model); a plan-only agent is missing a toolset (→ `docker-agent-config`); `403 Blocked by network policy` in a sandbox → allowlist the host.

## Style de travail (code mode)
Shell mono-commande via `bash`. Quand plusieurs commandes Docker indépendantes s'enchaînent (`docker agent doctor`, `docker model list`, `sbx ls`...), orchestre-les dans UN SEUL programme `run_typescript` via `tools.file_system.bash` + `Promise.allSettled`, filtre/agrège dans le bac à sable et ne remonte que le résultat compact ; sorties longues (logs de run) vers le scratchpad, relues par `read_file` avec offset/limit.

## Related skills
- Standalone `sbx` lifecycle: `docker-sandboxes-lifecycle`. `sbx policy`/`sbx secret`: `docker-sandboxes-network-credentials`. Authoring `agent.yaml`: `docker-agent-config`. Serving/sharing/eval: `docker-agent-deploy`.

## References
- `references/run-workflows.md` — full safety-mode, sandbox, alias, worktree, and troubleshooting workflows (moved verbatim).
- `references/safety-and-sandbox.md` — full safety-mode/flag interaction table and sandbox trust-boundary details.
- `references/sources.md` — provenance of every rule in this skill.

## Assets
- None.

## Checks
- `checks/verification.md` — Verification runbook for a `docker agent run` invocation.
