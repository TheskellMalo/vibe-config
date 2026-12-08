---
name: docker-sandboxes-lifecycle
description: Use when creating, running, reattaching, listing, stopping, or removing Docker Sandboxes (standalone `sbx` CLI, isolated microVMs) — "run claude in a sandbox", "isolate an agent from my repo", "clean up old sandboxes". Covers `sbx run`/`create` (built-in agents), bind mount vs `--clone`, extra `:ro` workspaces, `--name` reattach, `sbx ls`/`stop`/`rm`/`prune`, `sbx exec`, `sbx cp`, `sbx ports`.
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`, `scripts/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Standalone `sbx` CLI (not the legacy `docker sandbox` plugin wrapper). Source-verified against docker/sandboxes (github.com/docker/sandboxes) @ commit df5c96ba60484fa2c375469dbac912c205da6c37. Cross-checked against an installed sbx v0.42.0-503-g951b7f6d7 (commit 951b7f6d7f6bb260fac15077b607109ffe8ae012, older than the pinned source); one source-only behavior change is called out in `references/sbx-rm-prune.md` (`sbx prune --filter`). `docker_help` does not cover standalone `sbx` syntax.

# Docker Sandboxes: Local Lifecycle & Workspace Isolation

## Overview
Docker Sandboxes (`sbx`) runs an AI coding agent inside an isolated microVM with its own filesystem, network, and Docker daemon. This skill owns the local sandbox lifecycle — create, reattach, list, stop, remove — and the workspace isolation choice (bind mount vs `--clone`). Not covered: network policy, credentials, `sbxenv.yaml`, kit authoring (see Related skills).

## When to use / not use
- Use for: start/reattach/stop/remove a local `sbx` sandbox; agent working on a repo without a writable host bind (`--clone`); extra read-only workspaces; `sbx cp`/`sbx exec`/`sbx ports`; cleanup (`sbx rm`/`sbx prune`) with destructive consequences understood.
- Not for: `docker agent run --sandbox` / `docker agent sandbox` (`docker-agent-run` — establish which CLI the user means first); network reachability or credentials (`docker-sandboxes-network-credentials`); `sbxenv.yaml` (`docker-sandboxes-env`); kit `spec.yaml` (`docker-sandboxes-kits`); `sbx --cloud` (out of scope, local daemon only).

## Core guidance (condensed — details: `references/sbx-create-run.md`, `references/clone-and-workspaces.md`, `references/sbx-rm-prune.md`)
- **Create vs run:** `sbx run AGENT [PATH...]` = create-if-needed + attach; `sbx create AGENT [PATH...]` = create only (then `sbx run --name`); `--detached`/`-d` prints the ID and exits. `AGENT` is a built-in name or a kit reference (relative local refs must be explicit paths like `./my-kit`). **Omitted path differs:** `sbx run claude` mounts cwd; `sbx create claude` mounts **nothing** — pass a path explicitly with `create`. Reattach with `sbx run --name NAME` (bare `sbx run NAME` is deprecated). Details: `references/sbx-create-run.md`.
- **Workspace isolation:** default is a read/write bind at the same host path; `--clone` (creation-time only) gives a private in-container clone with the host repo mounted read-only (preconditions: explicit PATH in a real git repo, not a worktree/submodule; commits come back via `git fetch sandbox-<name>`, survivor refs at `refs/sandboxes/<name>/*`). Extra positional paths mount read-only with `:ro` — **`:ro` blocks writes, not reads; never mount a secrets/credentials file** (use the credential store, `docker-sandboxes-network-credentials`). Details: `references/clone-and-workspaces.md`.
- **List/stop/remove (garde-fous):** `sbx ls` (`--json`, `-q`); `sbx stop` keeps state. `sbx rm` is **irreversible** — removes containers, worktrees, state, sandbox-scoped secrets, and for clone-mode sandboxes every unfetched commit: fetch first (`git fetch sandbox-<name>`), use `--force` only after reviewed consent, never by habit. `sbx prune` touches only **stopped** sandboxes but is still irreversible bulk removal — always `--dry-run` first, read clone-commit warnings, flag is `--filter until=VALUE` (`since=` is legacy on older builds). Details: `references/sbx-rm-prune.md`.
- **Ad-hoc:** `sbx cp SRC DST` (exactly one side `SANDBOX:PATH`; no sandbox-to-sandbox); `sbx exec [flags] SANDBOX CMD...` (starts if stopped; flags mirror `docker exec`); `sbx ports SANDBOX [--publish/--unpublish SPEC]` (`-p` on create/run only takes effect at creation).
- **Sizing/naming:** `--cpus` (0 = all host CPUs) and `--memory`/`-m` (default 50% host RAM, clamped 512 MiB–32 GiB) are create-time-only; `--name` rules: ≥2 chars, `[a-zA-Z0-9.-]`, ≤63 chars, starts/ends alphanumeric, `default` reserved.

## Style de travail (code mode)
Shell mono-commande via `bash`. Pour un diagnostic ou un cleanup, orchestre dans UN SEUL programme `run_typescript` via `tools.file_system.bash` + `Promise.allSettled` les commandes en lecture seule (`sbx ls --json`, `git remote -v`, `git for-each-ref refs/sandboxes/...`, `sbx prune --dry-run`), agrège/filtre dans le bac à sable (quels sandboxes, quels commits non fetchés) et ne remonte que ce résumé compact AVANT toute commande destructive ; `sbx rm`/`prune` ne sont jamais exécutés dans le même programme que le diagnostic, et seulement après confirmation explicite.

## Related skills
- `docker agent run --sandbox` / `docker agent sandbox`: `docker-agent-run`. Network egress + credentials: `docker-sandboxes-network-credentials`. `sbxenv.yaml`: `docker-sandboxes-env`. Kit `spec.yaml`: `docker-sandboxes-kits`.

## References
- `references/sbx-create-run.md` — create vs run, agent names, reattach forms (moved verbatim).
- `references/clone-and-workspaces.md` — bind vs `--clone`, preconditions, refspecs, `:ro` workspaces (moved verbatim).
- `references/sbx-rm-prune.md` — `sbx rm`/`sbx prune` destructive detail incl. `--filter until=` (moved verbatim).
- `references/sources.md` — provenance for every rule (help captures, source paths, docs URLs).

## Assets
- None.

## Checks
- `checks/verification.md` — runbook for sandbox lifecycle commands (unexecuted; run manually with an isolated `--app-name`, never with `--force` except consented cleanup of the runbook's own uniquely-named test sandboxes).
