---
name: docker-sandboxes-kits
description: Use when authoring, validating, packaging, signing, or composing a kit `spec.yaml` (`sbx kit ...`) — "add a tool to a sandbox agent", "publish a kit", "give a mixin credentials/network access". Covers kit-spec v2 (`kind: sandbox`/`mixin`, `sandbox:`, `permissions.network`, `credentials`, `setup`, `volumes`, `args`, `extends`, `mixins`), composition via `--kit`/`sbx kit add`, and distribution.
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`, `scripts/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Requires standalone sbx with sbx kit support and kit-spec schemaVersion "2", not the legacy docker sandbox wrapper. Verified against docker/sandboxes df5c96ba60484fa2c375469dbac912c205da6c37; installed-help version and provenance are in references/sources.md. docker_help does not cover standalone sbx.

# Docker Sandboxes: Kits (spec.yaml)

## Overview
A **kit** is a directory (or ZIP/OCI/git artifact) with a `spec.yaml` plus an optional `files/` tree, composed into a sandbox at `sbx create`/`sbx run --kit`/`sbx env`/`sbx kit add` time. This skill owns kit-spec v2 authoring, validation, and distribution; runtime meaning of credentials/network goes to `docker-sandboxes-network-credentials`, the sandboxes themselves to `docker-sandboxes-lifecycle`.

## When to use / not use
- Use for: writing/validating/packing a `kind: sandbox` or `kind: mixin` spec; a mixin adding a tool/credential/network/files to a built-in agent; publishing/pulling/signing/verifying a kit on OCI; debugging validation, `--kit-arg` substitution, or `sbx kit add`'s recreate-aware requirement.
- Not for: sandbox lifecycle (`docker-sandboxes-lifecycle`); runtime credential/network meaning or standalone secrets/policy (`docker-sandboxes-network-credentials`); the `sbxenv.yaml` file referencing kits (`docker-sandboxes-env`).

## Core guidance (condensed — details: `references/spec-v2-fields.md`, `references/kit-egress-credentials.md`, `references/kit-setup-volumes-args.md`, `references/kit-command-table.md`)
- **`kind`:** exactly one `kind: sandbox` per sandbox; any number of `kind: mixin` layer on top. A mixin **must not** declare `sandbox:`, `extends:`, or `mixins:`. Every kit needs `schemaVersion: "2"`, `kind`, and `name` matching `^[a-z0-9]([a-z0-9-]{0,62}[a-z0-9])?$`; decoding is **strict** (any unrecognized field is a hard error).
- **Duplicate-service rule:** do not redefine a base agent's credential in a mixin (`shell`, `docker-agent`, `opencode` already own `github`); an additive routing-only `apiKey.inject` entry (`required: false`) can extend it; OAuth belongs on sandbox kits, never mixins. Details: `references/spec-v2-fields.md`.
- **`sandbox:` block (sandbox kits only):** required unless `extends:` a parent supplying it; `image:` + `entrypoint:`/`command:` (`{default, interactive}` or bare list); `sandbox.build:` is accepted but not built by this runtime (must still set `image:`); simplest real kit: `extends: shell` and omit `sandbox:` — see `assets/spec-sandbox.yaml`.
- **Egress `permissions.network`:** allow/deny shapes (exact host, host+port, `*.`/`**.` wildcards, CIDR; no port ranges); **deny wins within domain or within CIDR rules**, and a decisive domain decision precedes CIDR — never rely on a CIDR deny alone against an allowed hostname. Allow lists are additive across composition and **never claim a host is blocked without checking the effective decision** (`sbx policy check network --sandbox <name> <host>`). Full rules: `references/kit-egress-credentials.md`.
- **`credentials`:** declares `service` + injection target (`apiKey.inject[]` with `domain` + `header`+`format` (one `%s`) or `scheme:` sugar; `proxyManaged` sentinel; `oauth` with `tokenEndpoint` + sentinels). **`oauth.passthrough: true` is a security downgrade** (real token in-container) — only when the kit's design requires it, and say so in `description`. Details: `references/kit-egress-credentials.md`.
- **`setup`:** `install` (string, `sh -c`, once), `startup` (list, every start — **must be idempotent**), `files` (startup writes, `${WORKDIR}` only) — distinct from the static `files/` tree; lists concatenate in `--kit` order; root install steps must `chown` back to `agent`. **`volumes:`** are create-time only (skipped by `sbx kit add`) and every block volume **must set `size:`** (50 GiB default otherwise). Details: `references/kit-setup-volumes-args.md`.
- **`args`:** v2-only block, `default` or `required: true`; reference `${{ kit.args.NAME }}` (quote in string fields); every reference must be declared; supply via `--kit-arg`/`--kit-args-file`. **Never pass a secret via `--kit-arg` — values are not masked.** **`extends`/`mixins`:** `extends:` resolves built-in agent names only; `mixins:` accepted with warning, not applied — use `--kit`/`sbx kit add`; `requires.agent` is mixin-only. Details: `references/kit-setup-volumes-args.md`.
- **Validate/package/distribute:** command table (validate/inspect/pack/pull/push/provenance/sign/verify/add — incl. "validate never composes against a base agent", "`kit add` injects mixins only") moved to `references/kit-command-table.md`; full flags and worked examples in `references/kit-distribution-commands.md`.

## Style de travail (code mode)
Shell mono-commande via `bash`. Pour valider/comparer plusieurs kits, orchestre dans UN SEUL programme `run_typescript` via `tools.file_system.bash` + `Promise.allSettled` les commandes indépendantes (`sbx kit validate` sur chaque référence, lecture des `spec.yaml`), agrège les erreurs de validation dans le bac à sable et ne remonte que le résumé par kit ; sorties verbeuses (`sbx kit inspect --json`, provenance) vers le scratchpad, relues par `read_file` avec offset/limit. Ne jamais passer de secret en `--kit-arg` dans ces programmes.

## Related skills
- Sandboxes a kit composes into (`sbx create`/`run --kit`, `sbx kit add`): `docker-sandboxes-lifecycle`. Runtime meaning of `credentials:`/`permissions.network:` and secret storage: `docker-sandboxes-network-credentials`. The `sbxenv.yaml` referencing kits: `docker-sandboxes-env`.

## References
- `references/spec-v2-fields.md` — complete v2 field table (common, sandbox-only, mixin-only, shared blocks).
- `references/kit-egress-credentials.md` — egress rules + credentials detail (moved verbatim).
- `references/kit-setup-volumes-args.md` — setup/volumes/args/extends/mixins detail (moved verbatim).
- `references/kit-command-table.md` — validate/inspect/pack/pull/push/provenance/sign/verify/add table (moved verbatim).
- `references/kit-distribution-commands.md` — full flags and worked examples for the distribution commands.
- `references/sources.md` — provenance for every rule (spec package, SPEC-v2.md, help captures, docs URLs).

## Assets
- `assets/spec-sandbox.yaml` — minimal genuine `kind: sandbox` kit (`extends: shell`).
- `assets/spec-mixin.yaml` — minimal genuine `kind: mixin` kit (egress-only, no credentials).

## Checks
- `checks/verification.md` — schema, composition, egress, and kit-add checks (unexecuted integration runbook; isolated `--app-name`, no registry publishing or signing).
