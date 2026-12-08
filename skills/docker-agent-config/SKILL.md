---
name: docker-agent-config
description: Use when creating or editing an agent.yaml/.yml/.hcl for Docker Agent (cagent): agents, models/providers, built-in or MCP toolsets, multi-agent teams (sub_agents), named commands. Covers agent properties (model, instruction, toolsets, sub_agents, fallback). Triggers: "build an AI agent with Docker", "coding agent config", "add a tool to my agent", "team of agents".
license: Apache-2.0
---

> **Vibe note.** In Vibe, run commands with the `bash` tool (PowerShell; git-bash ships with Git on Windows and runs `.sh` scripts), read/write files with `read_file`/`write_file`/`edit`, script with `run_typescript`, spawn sub-agents with `agents.spawn`, and open previews with the `browser` plugin. Support files (`assets/`, `checks/`, `references/`) live next to this `SKILL.md` in the skill's own directory — reference them by paths relative to that directory.

**Requirements:** Requires the docker-agent CLI plugin (Docker Desktop 4.63+, or standalone via Homebrew/GitHub releases). Verified against docker-agent as shipped with Docker CLI 29.7.2. Config directories still use the legacy `cagent` name (`~/.config/cagent`, `~/.cagent`).

# Docker Agent Configuration

## Overview
Docker Agent (the CLI is `docker agent`, the open-source project is `cagent`)
runs AI agents declared in a YAML file instead of application code. This
skill owns the `agent.yaml` artifact: the `agents` section (each entry's
`model`, `instruction`, and its own `toolsets`/`sub_agents`), the top-level
`models`/`providers` sections referenced from agents, and a top-level
`commands` group agents can opt into with `use_commands`. It does not cover
invoking the CLI or serving/sharing the config — see Related skills.

## When to use this skill
Activate this skill when:
- The user is creating, editing, or reviewing an `agent.yaml`/`agent.yml`/`agent.hcl` file.
- The user wants to add a tool/toolset, an MCP server, or a sub-agent to an agent config.
- The user wants to choose or configure a model/provider (OpenAI, Anthropic, Google, Bedrock, Docker Model Runner, custom endpoint) for an agent.
- The user wants a multi-agent "team" with a coordinator delegating to specialists.

## Do not use this skill when
- Running the CLI (`docker agent run` flags, `--safety`, `--sandbox`, aliases, worktrees) — use `docker-agent-run`.
- Exposing an agent as a server (`serve mcp/api/a2a/acp/chat`), distributing it (`share push/pull`), or evaluating it (`--baseline`) — use `docker-agent-deploy`.
- A generic Dockerfile or Compose service unrelated to Docker Agent — use `docker-build-strategies` or `docker-compose-patterns`.

## Core guidance

- **File structure**: at least one agent under top-level `agents:`; `root` (or the first agent) is the entry point. Required properties: `model`, `description`, `instruction` (or `instruction_file`, mutually exclusive, relative path only). YAML snippets and rules: `references/agent-yaml-patterns.md`.
- **Models/providers**: inline `provider/model` shorthand vs named `models:` entries (prefer named when tuning `temperature`/`max_tokens`/`thinking_budget` or sharing across agents); never hardcode API keys — use env vars / `docker agent setup`; prefer `dmr/` for offline/no-third-party agents; use `fallback` for resilience; custom endpoints via `providers:` with `base_url` + `token_key`. Snippets: `references/agent-yaml-patterns.md`; provider/credential table: `references/toolsets-and-providers.md`.
- **Toolsets**: built-ins need no dependency (`filesystem`, `shell`, `think`, `todo`, `tasks`, `memory`, `fetch`, `background-jobs`, `script`, `lsp`, `api`); add `type: todo`/`shell` when an agent plans but never acts; prefer Docker MCP catalog refs (`type: mcp`, `ref: docker:...`) for external tools; `defer: true` for on-demand loading; `readonly: true` on the agent restricts every toolset to read-only. Full table and MCP modes: `references/toolsets-and-providers.md`.
- **Multi-agent teams**: coordinator delegates via `sub_agents: [name, ...]` (auto-enables `transfer_task`); OCI refs allowed but pin to a digest in production; `commands:` with `agent:` makes the user *become* that agent. Template: `assets/team-agent.yaml` (keep the reviewer's `readonly: true`). Details: `references/teams-and-safety.md`.
- **Safety and hygiene**: `redact_secrets: true` on agents running shell/fetch on untrusted input (defense in depth, not a guarantee); `max_iterations` to bound autonomous loops; never put credentials in `instruction`/prompts — `${env.VAR}` expands into prompt text; credentials go through `docker agent setup` / env vars / `token_key` (names a variable, never a value). Details: `references/teams-and-safety.md`.

## Style de travail (code mode)

Mono-command skill: validate the config with `bash` (`docker agent debug config`, `docker agent debug toolsets`, `docker agent doctor`, then a smoke `docker agent run --exec` — runbook in `checks/verification.md`); edit YAML with `read_file`/`edit`/`write_file`. If several configs must be checked, loop over them in one `run_typescript` program and return only the pass/fail summary per file.

## Related skills
- For running the agent (`docker agent run`, safety modes, sandbox, aliases), use `docker-agent-run`.
- For serving, sharing, or evaluating the agent, use `docker-agent-deploy`.

## References
- `references/agent-yaml-patterns.md` — agents/models/providers YAML patterns and snippets.
- `references/teams-and-safety.md` — sub_agents/teams, OCI pinning, secrets hygiene.
- `references/toolsets-and-providers.md` — full built-in toolset list, MCP connection modes, provider/env-var table.
- `references/sources.md` — provenance of every rule in this skill.

## Assets
- `assets/team-agent.yaml` — a runnable multi-agent team template (coordinator + coder + reviewer).

## Checks
- Before running an agent, follow `checks/verification.md` to confirm its
  resolved config, exposed tools, and provider connectivity, then smoke-test it.
