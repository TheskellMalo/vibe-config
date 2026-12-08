---
name: docker-sandboxes-network-credentials
description: Configure Docker Sandboxes (`sbx`) network egress or credentials: `sbx policy init/allow/deny/ls/inspect/log/check/rm network` (global/`--sandbox`, deny wins) and `sbx secret set/set-custom/ls/rm/import` (secrets, dynamic `--ref`/`--command`, registry pulls host-only by default). Triggers: "let the agent call an internal API", "block network access", "give the agent a token", "private registry image".
license: Apache-2.0
---

> **Vibe note.** Run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, open previews with the `browser` plugin. Support files (`checks/`, `references/`) live next to this `SKILL.md` — reference them by paths relative to that directory.

**Requirements:** standalone `sbx` CLI (not the legacy `docker sandbox` plugin wrapper). Source-verified against repository docker/sandboxes @ commit df5c96ba60484fa2c375469dbac912c205da6c37, cross-checked against an installed sbx v0.42.0-503-g951b7f6d7 (commit 951b7f6d7f6bb260fac15077b607109ffe8ae012); no source-only differences for the commands covered. `docker_help` does not cover standalone `sbx` syntax.

# Docker Sandboxes: Network Policy & Credentials

## Overview

This skill owns `sbx policy` (network egress) and `sbx secret` (service secrets and registry credentials). The proxy enforces egress policy and injects stored credentials on matching domains. Full command reference: `references/commands.md`; provenance: `references/sources.md`; manual test runbook: `checks/verification.md`.

## When to use / not use

Use when the user wants to allow, deny, or inspect which hosts a sandbox (or all sandboxes) can reach; give an agent an API key, OAuth token, or other credential without exposing the raw value inside the sandbox; pull a private template image or kit from an authenticated registry; or debug a blocked network request or a credential that isn't being injected.

Do not use for: `docker agent run --sandbox` / `docker agent sandbox` (→ `docker-agent-run`); creating, reattaching to, or removing a sandbox itself (→ `docker-sandboxes-lifecycle`); declaring `secrets:`/`registries:`/`bindings:` in a checked-in `sbxenv.yaml` (→ `docker-sandboxes-env`); a kit's own `credentials:`/`permissions.network:` block in a `spec.yaml` (→ `docker-sandboxes-kits`). If the CLI is unclear, establish whether the user runs Docker Agent or standalone `sbx` before choosing commands.

## Workflow

1. Establish scope: global policy vs `--sandbox NAME`; secrets likewise (service `--sandbox`, registry `--all-sandboxes`/`--sandbox`/host-only default).
2. **Network**: `sbx policy init <allow-all|balanced|deny-all>` once (balanced recommended) → `allow/deny network RESOURCES` → verify with `policy check network` / `policy log` → remove one rule with `policy rm network --id|--resource` (retain `--sandbox` for sandbox-scoped rules). Deny always wins over allow; creation-time `--deny-network` on `sbx create`/`sbx run` only narrows egress. Details: `references/commands.md`.
3. **Service secrets**: `sbx secret set SERVICE` (proxy injects on matching domains; sandbox sees a sentinel), dynamic `--ref`/`--command` with `--refresh`, `set-custom --env/--host` for unsupported services, `import` from host env vars; list with `secret ls` (never reveals values), remove with `secret rm`. Details: `references/commands.md`.
4. **Registry credentials**: `sbx secret set --registry HOST --password-stdin [--all-sandboxes|--sandbox NAME]`, `--registry-auth-endpoint` for cross-host Bearer endpoints, per-scope removal semantics. Details: `references/commands.md`.

## Guardrails (never skip)

- **`sbx policy reset` is destructive**: it deletes the entire local policy store and stops the daemon and every currently running sandbox. Never propose it as a first troubleshooting move — use targeted `sbx policy rm network`; reserve `reset` for rebuilding the store from scratch, and warn the user that running sandboxes will stop before running it.
- **Never pass a secret as a plain `--env`, `--kit-arg`, or `--env-arg` value** — it lands as literal, unmasked text in the sandbox environment, in `sbx env plan`'s state file, and potentially in shell history. Use `sbx secret set` (or `sbxenv.yaml` `secrets:`/`registries:`, same store) instead.
- **`--command` and `--ref` resolve on the host with your own privileges and are trusted execution** — never point `--command` at anything an untrusted file or an agent's own output could influence.
- Storing a secret does not grant network access (egress is separate — `policy check` first). **OAuth passthrough** (`oauth.passthrough: true`, e.g. the built-in `devin` kit) forwards the real token to the sandbox — an exception, not a no-exposure guarantee; never enable it just to bypass an authentication failure.
- Egress policy does not protect a real credential once leaked outside the sandbox — revoke or rotate it. Restrict token privileges as well as network access.

## Style de travail (code mode)

Mostly mono-command: run each `sbx` command via `bash`, one at a time (mutations are sequential). Read-only inspection (`policy ls --wide`, `policy check`, `policy log`, `secret ls --json`) can be batched in a single `bash` invocation. Never print secret values — `secret ls` metadata only, no raw values in output or files.

## References

- `references/commands.md` — full command reference (network policy, service secrets, registry credentials, with examples).
- `references/sources.md` — provenance for every rule (help captures, source paths, docs URLs).
- `checks/verification.md` — verification runbook (unexecuted; run manually with an isolated `--app-name`, no real secret values).
