---
name: docker-build-strategies
description: Use this skill when writing, reviewing, or optimizing Dockerfiles, even if the user just says their image is too large, their build is slow, or they need to harden a container for production. Covers multi-stage builds, layer caching, .dockerignore, non-root users, and image size optimization.
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`, `scripts/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Requires Docker 23.0+ (BuildKit default). On Docker 20.10–22.x, set DOCKER_BUILDKIT=1 before building.

# Docker Build Strategies

## Overview
Rules and patterns for writing/reviewing production-quality Dockerfiles: multi-stage builds, cache behavior, non-root execution, build-context hygiene, runtime image size.

## When to use / not use
- Use when the main task is image-build quality: new Dockerfile, size/speed/security optimization, review, `.dockerignore`.
- Not for: first-pass project scaffold (`docker-project-foundations`), Compose service wiring/debugging (`docker-compose-patterns`).

## Core guidance (condensed — details: `references/multi-stage-builds.md`, `references/layer-caching.md`, `references/build-secrets.md`)
- **Multi-stage builds:** name every stage (`AS build`, `AS runtime`); smallest appropriate runtime base (`distroless`/`alpine`/`slim`); `COPY --from=build` only the final artifact; prefer `COPY --link`. Language patterns: `references/multi-stage-builds.md`; templates: `assets/Dockerfile.go`, `assets/Dockerfile.nodejs`, `assets/Dockerfile.python`.
- **Layer caching:** order instructions least→most frequently changed; put dependency manifests + install before source `COPY`; use BuildKit cache mounts (`--mount=type=cache,target=...` per package manager, `sharing=locked` for apt/apk); bind-mount manifests into install steps that only read them; pin base tags/digests, never `latest` in production; combine related `RUN` with `&&`. Details: `references/layer-caching.md`.
- **Build secrets / SSH — never bake credentials into the image:** never pass secrets via `ARG`/`ENV` (inspectable via `docker history`), never `COPY` credential files into the context, never echo/expand a secret inside a `RUN` (layers + `--progress=plain` logs). Use `RUN --mount=type=secret` (with `required=true/false`) and `RUN --mount=type=ssh` (populate `known_hosts` via `ssh-keyscan` or pinned keys — never `StrictHostKeyChecking=no`); invoke buildx with `--secret id=...,src=...` and `--ssh default[=<key-file>]`, exposing only the needed key. `.dockerignore` exclusions of `.env`/credentials are defense in depth, not the primary mechanism. Full checklist: `references/build-secrets.md`.
- **.dockerignore:** always generate one alongside the Dockerfile (`.git/`, `node_modules/`, `__pycache__`, `.venv/`, `vendor/`, `*.md`, `docs/`, build outputs, `.env` and any secrets). Template: `assets/dockerignore-example`.
- **Non-root user:** always run the final image as a non-root user — dedicated user/group in the runtime stage, `COPY --chown=<uid>:<gid>` (numeric UID:GID when combined with `--link`), `USER` after all file operations and before `ENTRYPOINT`/`CMD`; `USER nonroot:nonroot` on distroless.
- **Image size:** `FROM scratch`/distroless/Alpine runtime; package installs via cache mounts (no `rm -rf` cleanup needed); no docs/man/debug tools in the runtime image; aggressive `.dockerignore`.
- **General rules:** `# syntax=docker/dockerfile:1` first line; `WORKDIR` before any `COPY`/`RUN`; exec-form `ENTRYPOINT` (`["binary"]`); `EXPOSE` for the listen port; OCI `LABEL`s.

## Style de travail (code mode)
Shell mono-commande via `bash`. Pour une vérification qui enchaîne plusieurs commandes indépendantes (`docker build`, `docker images`, `docker inspect`, `docker history`), orchestre-les dans UN SEUL programme `run_typescript` via `tools.file_system.bash` + `Promise.allSettled`, calcule tailles/diffs dans le bac à sable et ne remonte que le résumé compact ; grosse sortie (`docker history`, build logs) vers le scratchpad, relue par `read_file` avec offset/limit. Ne jamais afficher de valeur de secret, même masquée.

## Related skills
- First-time scaffolding: `docker-project-foundations`. Compose wiring: `docker-compose-patterns`. Destructive CLI commands: `docker-destructive-guardrails`.

## References
- `references/multi-stage-builds.md` — Language-specific multi-stage patterns (Go, Node.js, Python, Java).
- `references/layer-caching.md` — Layer ordering, cache invalidation, BuildKit cache mounts.
- `references/build-secrets.md` — Full build-secrets/SSH checklist (moved verbatim from the body).

## Assets
- `assets/Dockerfile.go` / `assets/Dockerfile.nodejs` / `assets/Dockerfile.python` — multi-stage templates with non-root user.
- `assets/dockerignore-example` — `.dockerignore` template.

## Scripts
- **`scripts/verify-build.sh`** — builds the Dockerfile in the current directory, then reports image size and configured user. Run from the project root with the script path resolved under this skill's directory: `bash "<base-directory-of-this-skill>/scripts/verify-build.sh" [--help] [IMAGE_NAME]`. Fallback if the skill dir cannot be resolved: `docker build -t verify-build-test .`, `docker images verify-build-test`, `docker inspect verify-build-test --format '{{.Config.User}}'`. Exit `0` on success/help, failing command's status on failure, `2` on invalid arguments.

## Checks
- `checks/verification.md` — Detailed verification runbook for manual review.
