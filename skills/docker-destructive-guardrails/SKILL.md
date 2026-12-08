---
name: docker-destructive-guardrails
description: Use before running or recommending any Docker command that deletes/wipes/resets irreversibly — "clean up", "nuke it", "tear down". Covers generic CLI destructive commands (`rm`/`rm -f`, prunes, `kill`, `rmi`, `buildx rm`, `context rm`, standalone `volume rm`) and indexes Compose/sandbox ones. Core rule: state what will be lost and get explicit confirmation first, except narrow Tier 1 container cleanup.
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`, `scripts/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Applies to any Docker CLI version. This is a behavioral guardrail skill, not a Dockerfile or Compose authoring skill.

# Docker Destructive Command Guardrails

## Overview
Cross-product policy for destructive/irreversible Docker CLI operations. Use it whenever a task could lead to one, even if the user never names the command. Covers the generic Docker CLI commands with no home in a more specific skill, and indexes where Compose/sandbox/Desktop destructive commands are documented.

## When to use / not use
- Use when the user says "clean up", "clear the cache", "start fresh", "wipe everything", "nuke it", "reset", "force remove", "tear down" without naming a command; when the agent is considering `docker rm`, `docker rm -f`, `docker container prune`, `docker kill`, `docker stop`, `docker system prune`, `docker rmi`/`docker image rm`, `docker image prune -a`, `docker network rm`/`prune`, `docker builder prune`, `docker buildx rm`, `docker context rm`, or standalone (non-Compose) `docker volume rm`/`prune` as a fix for an unrelated problem; or for a cross-product overview.
- Not for: Compose-specific destructive commands (`docker compose down -v`, `compose rm -v`, volume rm/prune in a Compose project → `docker-compose-patterns`); authoring/reviewing Dockerfile or compose.yaml with no deletion; non-Docker operations (git, filesystem, cloud).

## Core guidance — the guardrails

**Core rule for every command in scope: state exactly what will be deleted, stopped, or lost, and get explicit confirmation from the user before running it.** Never run a destructive command as a default troubleshooting or "just clean it up" reflex — disk space, stuck containers, and stale caches almost always have a narrower, non-destructive fix. Per-command flags, blast radius, and safe alternatives: `references/docker-cli-destructive-commands.md` and `references/per-command-summary.md`.

Container-lifecycle commands are split into two tiers; `docker stop` follows its own reversible-action rule. Every other in-scope command follows the flat core rule with no exceptions.

### Tier 1 — low-friction container cleanup
Applies only to `docker rm <name>` on an already-stopped container and `docker rm -f <name>` on a container the agent itself created and started earlier in the same session purely for testing/debugging (the `-f` carve-out applies even when still running). All must hold: container already stopped, or created/started by the agent this session for testing/debugging; no known unpersisted state at risk; one specific identified container, not an unscoped sweep; explicit user ask this session, not the agent's own initiative. Then: remove, state what was done, proceed — no blocking confirmation.

### Tier 2 — container commands needing confirmation
`docker kill` is always Tier 2. Also Tier 2: `docker container prune` (sweeps every stopped container on the host), `docker rm -f` on any container not meeting every Tier 1 condition, any unscoped sweep (e.g. `docker rm -f $(docker ps -aq)`), a container the agent didn't create and has no context on, and any action on the agent's own initiative. Same confirmation bar as the flat rule — no exceptions.

### `docker stop` — reversible, outside the tier model
`docker stop` removes nothing (restartable with `docker start`) but interrupts a running process and discards unpersisted in-container state. On the agent's own test/debug container this session: treat like Tier 1. On any other container: state that it will stop and unsaved in-memory state will be lost, then get confirmation first.

### Per-command notes
The per-command bullet list (what each of `system prune`, `rmi`, `image prune -a`, `network rm`/`prune`, `builder prune`, `buildx rm`, `context rm`, standalone `volume rm`/`prune` deletes, and flag caveats) moved verbatim to `references/per-command-summary.md`.

## Style de travail (code mode)
Shell mono-commande via `bash`. Avant toute commande destructive, lister d'abord l'impact dans UN SEUL programme `run_typescript` via `tools.file_system.bash` + `Promise.allSettled` (`docker ps -a`, `docker images`, `docker volume ls`, `docker system df -v`...), agréger dans le bac à sable ce qui sera réellement supprimé, et ne présenter au contexte que ce résumé compact avant de demander confirmation ; ne jamais exécuter la commande destructive dans le même programme que le diagnostic.

## Related skills
- Compose-specific destructive commands: `docker-compose-patterns` (this skill only indexes them; it owns the standalone non-Compose `volume rm`/`prune`).
- Dockerfile internals (non-destructive): `docker-build-strategies`. First-time scaffolding: `docker-project-foundations`. sbx destructive commands (`sbx rm`, `sbx prune`): `docker-sandboxes-lifecycle`. Docker Desktop guardrails: pending their own skill — see `references/cross-skill-destructive-command-index.md`; do not assume their content until shipped.

## References
- `references/docker-cli-destructive-commands.md` — per-command exact flags, what's deleted, safe/scoped alternative.
- `references/per-command-summary.md` — per-command summary bullets (moved verbatim from the body).
- `references/cross-skill-destructive-command-index.md` — cross-product table incl. pending Docker Desktop placeholder.

## Assets
This skill has no bundled assets.

## Checks
- `checks/verification.md` — manual review runbook, including example bad/good dialogues for destructive-command requests.
