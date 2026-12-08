---
name: docker-sandboxes-env
description: Use when authoring or running a declarative `sbxenv.yaml` for Docker Sandboxes (`sbx env create/run/plan/exec/rm`) — "check in a sandbox config", "reproducible onboarding". Covers the schema (agent, kits, workspace, args, secrets, registries, bindings, mcp, ports, sandboxOptions), host `lifecycle:` + approval plan, `-f`-style merge + user base layer, `writableEnvFiles`.
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`, `scripts/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Requires standalone sbx with sbx env support and sbxenv.yaml schemaVersion "1", not the legacy docker sandbox wrapper. Verified against docker/sandboxes df5c96ba60484fa2c375469dbac912c205da6c37; installed-help version and provenance are in references/sources.md. docker_help does not cover standalone sbx.

# Docker Sandboxes: Declarative sbxenv.yaml Environments

## Overview
`sbxenv.yaml` (schemaVersion `"1"`, EXPERIMENTAL) declaratively describes one sandbox environment — agent, kits, workspace mounts, env vars, secrets/registries/bindings, MCP servers, ports, host lifecycle commands — so `sbx env create|run|plan|exec|rm` stands it up reproducibly. This skill owns that file format end to end and delegates lifecycle semantics, the credential/network model, and the kit schema to their own skills.

## When to use / not use
- Use for: a checked-in reproducible environment definition instead of a long `sbx create`/`sbx run` command line; host-side setup/teardown tied to the sandbox lifecycle; parameterizing a shared file (`args:` + `--env-arg`); debugging approval prompts or skipped files/kits/secrets.
- Not for: the flag-based `sbx create`/`run`/`rm` workflow (`docker-sandboxes-lifecycle`); network policy / secrets independent of an env file (`docker-sandboxes-network-credentials`); the kit `spec.yaml` a `kits:` entry points at (`docker-sandboxes-kits`).

## Core guidance (condensed — details in `references/env-file-resolution.md`, `references/env-lifecycle-plan.md`, `references/env-secrets-blocks.md`, `references/env-schema-fields.md`)
- **File resolution:** the file is exactly `sbxenv.yaml` in a directory; required fields `schemaVersion: "1"` + `agent:` (`agent: shell` validates with no credentials). Multiple `PATH` args deep-merge in order, `docker compose -f`-style (later overrides, mappings merge, sequences concatenate). Details: `references/env-file-resolution.md`.
- **Naming/workspace/base layer:** sandbox name defaults to the mounted dir — two env files in one directory collide unless each sets `name:`. `workspace:` omitted mounts nothing; relative paths anchor to the declaring file's dir; `${{ env.projectDir }}`/`${{ env.fileDir }}` are the only expansions. With no `PATH`, a home-directory `.sbxenv.yaml` merges as a base layer (no `name:`, `workspace:` rooted at `${{ env.projectDir }}`). Details: `references/env-file-resolution.md`.
- **`args:`:** named inputs with `default` or `required: true` (+ `description`/`enum`/`pattern`), referenced as `${{ env.args.NAME }}`, supplied via `--env-arg NAME=VALUE` / `--env-args-file`. Details: `references/env-file-resolution.md`.
- **`lifecycle:` — host commands, run on the host with your own privileges:** `initialize` (every create/run, must be idempotent), `postCreate` (once), `preRemove` (before `sbx env rm`; failure is only a warning). **Garde-fous:** a file declaring lifecycle commands is asked about on every invocation — **never treat an untrusted file's or kit's lifecycle commands as pre-approved**, never enable `env.rememberHostCommands` for unreviewed commands; `sbx env exec` runs no lifecycle commands and requires an existing sandbox. Details: `references/env-lifecycle-plan.md`.
- **Plan/approval:** `sbx env plan` changes nothing; `create`/`run` show the plan and require approval — **never default to `-y`/`--auto-approve` for a file or kit you have not reviewed**. Details: `references/env-lifecycle-plan.md`.
- **Secrets/registries/bindings:** `secrets:`/`registries:` provision into the same store as `sbx secret set` at sandbox scope (removed by `sbx env rm`); `bindings:` merge into the global `credentials.yaml` and are left in place unless `--prune-bindings`. **Never write a literal secret value into a checked-in `sbxenv.yaml`** — use `ref:` or `command:`. Details: `references/env-secrets-blocks.md`.
- **Other blocks:** `kits:` (relative sources anchor to the declaring file), `additionalWorkspaces:` (needs `workspace:`), `mcp.servers:` (host-global, left by `sbx env rm`), `ports:` (torn down with the sandbox), `sandboxOptions:` (maps to remaining `sbx create` flags). Field shapes: `references/env-schema-fields.md`; details: `references/env-secrets-blocks.md`.
- **`sandboxOptions.writableEnvFiles` — security downgrade:** by default every mounted env file is read-only at its own path (so an agent can't rewrite the file that decides which host commands run); set `writableEnvFiles: true` only as a deliberate trust decision. Protection is complete only at a mount's root — `sbx env plan` flags subdirectory gaps. Details: `references/env-secrets-blocks.md`.

## Style de travail (code mode)
Shell mono-commande via `bash`. Pour valider un env file, orchestre dans UN SEUL programme `run_typescript` via `tools.file_system.bash` + `Promise.allSettled` les commandes indépendantes (`sbx env plan ...`, `sbx env validate` si disponible, lecture des fichiers référencés), compare/filtre dans le bac à sable et ne remonte que le résumé du plan (jamais les valeurs de secrets, même sous forme de digest — ne lire que la présence du digest) ; plan/dry-run verbeux vers le scratchpad, relu par `read_file` avec offset/limit. Ne jamais lancer `sbx env create/run` avec `-y` dans le même programme qu'une lecture de fichier non reviewé.

## Related skills
- Flag-based `sbx create`/`run`/`rm`: `docker-sandboxes-lifecycle`. Runtime meaning of secrets/policy + standalone policy config: `docker-sandboxes-network-credentials`. Kit `spec.yaml` schema: `docker-sandboxes-kits`.

## References
- `references/env-file-resolution.md` — file resolution, naming, workspace, base layer, `args:` (moved verbatim).
- `references/env-lifecycle-plan.md` — `lifecycle:` phases + approval plan (moved verbatim).
- `references/env-secrets-blocks.md` — secrets/registries/bindings, kits/mcp/ports/sandboxOptions, writableEnvFiles (moved verbatim).
- `references/env-schema-fields.md` — exact field shapes and YAML examples for the five blocks.
- `references/sources.md` — provenance for every rule (help captures, source paths, docs URLs).

## Assets
- `assets/sbxenv.yaml` — minimal safe example: `shell` agent mounting the declaring file's own directory, one static env var, no credentials — validates and plans without onboarding auth.

## Checks
- `checks/verification.md` — runbook for sbxenv.yaml commands (unexecuted; run manually with an isolated uniquely-named `--app-name`, never with real secret values or untrusted lifecycle commands auto-approved).
