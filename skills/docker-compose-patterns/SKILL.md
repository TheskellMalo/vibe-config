---
name: docker-compose-patterns
description: Use this skill when creating, modifying, or debugging Docker Compose configurations, even if the user just says they need to wire services together, add a database to their stack, or set up a local development environment with multiple containers. Covers service definitions, health checks, dependency ordering, volumes, networks, environment variables, and development overrides.
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`, `scripts/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Requires Docker Compose v2 (compose.yaml format).

# Docker Compose Patterns

## Overview
Rules for creating, reviewing, and debugging Compose configurations when the main artifact is `compose.yaml` / `compose.override.yaml` and the task is service wiring, not image-build internals.

## When to use / not use
- Use for: new `compose.yaml`, adding/modifying services, `compose.override.yaml` dev overrides, startup-ordering/connectivity debugging.
- Not for: first scaffold (`docker-project-foundations`), Dockerfile internals/caching/size (`docker-build-strategies`).

## Core guidance (condensed — details: `references/service-dependencies.md`, `references/volumes-and-networks.md`, `references/healthcheck-sidecar.md`)
- **File naming:** canonical `compose.yaml`; `docker-compose.yml`/`.yaml` are legacy.
- **Service definitions:** clear lowercase role names (`web`, `db`, `cache`, `worker`); pin image tags (never `latest`/omitted); `restart: unless-stopped` for long-running infra; `container_name` only when external tools need it.
- **Dependency modeling:** `depends_on` with `condition: service_healthy` for readiness; every health-conditioned dependency needs a `healthcheck`; bare `depends_on` only guarantees start, not readiness. Patterns: `references/service-dependencies.md`.
- **Health checks:** always on database services, using the native client (`pg_isready`, `redis-cli ping`, `mysqladmin ping`); start with `interval: 5s`, `timeout: 3s`, `retries: 3`, `start_period: 10s`. Distroless/scratch images have no shell — use a healthcheck **sidecar** sharing the app's network namespace: full example in `references/healthcheck-sidecar.md`; dependents reference the sidecar.
- **Volumes:** named volumes for persistent data, declared in top-level `volumes:`; bind mounts only for dev source syncing; never mount the Docker socket unless genuinely required. Patterns: `references/volumes-and-networks.md`.
- **Networks:** default network suffices for single-app stacks; custom networks only for isolation between service groups (bridge driver, descriptive names, top-level `networks:`).
- **Environment variables:** `environment:` for few non-sensitive values; `env_file:` for long lists; **never hardcode secrets in `compose.yaml`** — use `env_file:` or Docker secrets; dev defaults via `${VAR:-fallback}`, never bare plaintext passwords; add `.env` to `.gitignore`.
- **Development overrides:** `compose.override.yaml` (auto-loaded) for dev-only bind mounts, debug ports, dev env; `develop.watch` with `action: sync` (source), `rebuild` (dependency files), `sync+restart` (config needing restart); keep production settings in the base file. Examples: `assets/compose-dev-override.yaml`, `assets/compose-web-app.yaml`, `assets/bad-vs-good.md`.

### Destructive commands (garde-fou)
Before running any of these, **state exactly which data will be deleted and get explicit confirmation from the user** — never as a side effect of debugging/restarting/"cleaning up":
- `docker compose down -v` / `--volumes` — deletes named volumes incl. database data.
- `docker volume rm` / `docker volume prune` against a Compose project's volumes (standalone case: `docker-destructive-guardrails`). `external: true` volumes aren't project-managed — treat as standalone: `docker volume rm` without `-f` first, explicit confirmation before deleting.
- `docker compose rm -v` — deletes anonymous volumes of removed containers.
- Prefer `docker compose down` (no `-v`) or `docker compose restart` when volumes must survive.

## Style de travail (code mode)
Shell mono-commande via `bash`. Pour une vérification multi-commandes (`docker compose config --quiet`, `docker compose ps`, `docker inspect` sur plusieurs services), orchestre-les dans UN SEUL programme `run_typescript` via `tools.file_system.bash` + `Promise.allSettled`, parse/agrége la sortie dans le bac à sable et ne remonte que le résumé ; `docker compose config` (non `--quiet`) peut divulguer des credentials interpolés — préférer `--quiet` et sortir le détail vers le scratchpad si besoin.

## Related skills
- First-time scaffolding: `docker-project-foundations`. Dockerfile internals: `docker-build-strategies`. Destructive CLI outside Compose: `docker-destructive-guardrails`.

## References
- `references/service-dependencies.md` — `depends_on`, health-check patterns per database, startup ordering.
- `references/volumes-and-networks.md` — volume/bind-mount and network patterns.
- `references/healthcheck-sidecar.md` — distroless/scratch healthcheck sidecar example (moved verbatim from the body).

## Assets
- `assets/compose-web-app.yaml` — multi-service web app (app + Postgres + Redis) with health checks, dependencies, named volumes.
- `assets/compose-dev-override.yaml` — dev override (bind mounts, debug ports, Compose Watch).
- `assets/bad-vs-good.md` — before/after of common Compose mistakes.

## Scripts
- **`scripts/verify-compose.sh`** — validates the Compose project in the current directory with `docker compose config --quiet` (quiet: plain `config` can expose interpolated/env_file credentials). Run from the project root: `bash "<base-directory-of-this-skill>/scripts/verify-compose.sh" [--help]`; fallback: `docker compose config --quiet`. Exit `0` valid/help, non-zero of `config --quiet` on failure, `2` invalid args.

## Checks
- `checks/verification.md` — Detailed verification runbook for manual review.
