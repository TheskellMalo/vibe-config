---
name: mcp-builder
description: Guide for creating high-quality MCP (Model Context Protocol) servers that enable LLMs to interact with external services through well-designed tools. Use when building MCP servers to integrate external APIs or services, whether in Python (FastMCP) or Node/TypeScript (MCP SDK).
license: Complete terms in LICENSE.txt
---

> **Vibe note** — Tools available: `bash` (PowerShell or git-bash; `pip install -r scripts/requirements.txt` for Python deps, `npm`/`npx` for the TypeScript side), `read_file`/`write_file`/`edit`, `run_typescript`, `agents.spawn` (for parallel sub-agent work), the `browser` plugin, and the `web_search` connector. Support files are in this skill's directory: `reference/` (guides) and `scripts/` (evaluation tooling), referenced with paths relative to it. Vibe can mount the MCP server you build natively via its MCP config (stdio/http).

# MCP Server Development Guide

Create MCP servers whose quality is measured by how well they enable LLMs to accomplish real-world tasks. Four phases; full guides in `reference/`, evaluation tooling in `scripts/`.

## Process

### Phase 1 — Deep research and planning

- **Design principles**: balance comprehensive API coverage with workflow tools (prioritize coverage when unsure); consistent prefixed tool names (e.g. `github_create_issue`, `github_list_repos`); concise tool descriptions with filter/paginate support; actionable error messages with next steps.
- **Protocol**: start at `https://modelcontextprotocol.io/sitemap.xml`, then fetch pages with a `.md` suffix. Read `reference/mcp_best_practices.md` first.
- **Stack**: TypeScript recommended. SDK **v2** (`@modelcontextprotocol/server`) is the current stable release for new servers; v1 (`@modelcontextprotocol/sdk`) gets bug/security fixes only — if the project is v1, say so once and offer `npx @modelcontextprotocol/codemod@latest v1-to-v2 .`; never mix v1/v2 in one project. Transport: Streamable HTTP (stateless JSON) for remote, stdio for local. Guides: `reference/node_mcp_server_v2.md` (v2), `reference/node_mcp_server.md` (v1 only), `reference/python_mcp_server.md` (Python/FastMCP). SDK READMEs and docs indexes (URLs in the guides) via `web_search`/`browser`.
- **Plan**: review the service's API docs (auth, data models, key endpoints); list endpoints to implement, most common first.

### Phase 2 — Implementation (details in the language guide)

- Project structure per guide; v2 self-check at `reference/node_mcp_server_v2.md#verify-your-server`.
- Core infrastructure: API client with authentication, error-handling helpers, JSON/Markdown response formatting, pagination support.
- Tools: Zod (TS) / Pydantic (Python) input schemas with constraints and examples in field descriptions; `outputSchema` + `structuredContent` where possible; concise summary + parameter + return-type descriptions; async I/O with actionable errors; return text AND structured data; annotations `readOnlyHint` / `destructiveHint` / `idempotentHint` / `openWorldHint`.

### Phase 3 — Review and test

- Code quality: no duplication (DRY), consistent error handling, full type coverage, clear tool descriptions.
- Build/test: TypeScript `npm run build` + v2 self-check script + `npx @modelcontextprotocol/inspector`; Python `python -m py_compile your_server.py` + Inspector. Detailed checklists in the language guides.

### Phase 4 — Evaluations (`reference/evaluation.md`, tooling in `scripts/`)

- Create 10 evaluation questions: inspect available tools → explore with READ-ONLY operations → generate 10 complex, realistic questions → solve each yourself to verify the answer.
- Each question must be: independent, read-only, complex (multiple tool calls, deep exploration), realistic, verifiable (single string-comparable answer), stable over time.
- Output format: XML `<evaluation><qa_pair><question>…</question><answer>…</answer></qa_pair>…</evaluation>` (example: `scripts/example_evaluation.xml`); run with `scripts/evaluation.py`, inspect connections with `scripts/connections.py`.

## Style de travail (code mode)

- Batch independent fetches (web_search / browser loads of the sitemap, SDK READMEs, API docs) in ONE `run_typescript` program (`Promise.allSettled`); keep only compact summaries in context — full pages go to the scratchpad, read back with offset/limit if needed.
- Builds/tests run via `bash` (long ones in background with `process.start` + `process.output`); report pass/fail and only the first errors in the conversation — never paste build-output dumps.

## Reference files

- `reference/mcp_best_practices.md` — naming, response formats (JSON vs Markdown), pagination, transport selection, security/error handling
- `reference/node_mcp_server_v2.md` — TypeScript v2 guide (setup, server factory, Zod 4 schemas, full example, self-check, v1→v2 table)
- `reference/node_mcp_server.md` — TypeScript v1 guide (existing v1 projects only)
- `reference/python_mcp_server.md` — Python/FastMCP guide (init patterns, Pydantic models, `@mcp.tool`, complete examples, checklist)
- `reference/evaluation.md` — evaluation guide; `scripts/` — `evaluation.py`, `connections.py`, `example_evaluation.xml`, `requirements.txt`
