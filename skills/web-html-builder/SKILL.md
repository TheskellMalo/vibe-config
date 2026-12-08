---
name: web-html-builder
description: Suite of tools for creating elaborate, multi-component self-contained HTML web apps using modern frontend web technologies (React, Tailwind CSS, shadcn/ui), bundled into a single HTML file written into the workspace and opened with the browser plugin. Use for complex web apps requiring state management, routing, or shadcn/ui components - not for simple single-file HTML/JSX.
license: Complete terms in LICENSE.txt
---

> **Vibe note** — Tools available: `bash` (PowerShell; run the `.sh` scripts in `scripts/` via git-bash, which is installed with Git on Windows), `read_file`/`write_file`/`edit`, `run_typescript`, the `browser` plugin (to view/test the generated HTML), and `web_search`. Node 18+ and pnpm/npm are used through `bash`. Support files are in this skill's directory (`scripts/`), referenced with paths relative to it. In Vibe there is no "artifact" surface: the deliverable is a single self-contained HTML file in the workspace, shared by giving its absolute path and opening it with the `browser` plugin.

# Web HTML Builder

To build powerful frontend web apps as a single HTML file, follow these steps:
1. Initialize the frontend repo using `scripts/init-artifact.sh`
2. Develop your app by editing the generated code
3. Bundle all code into a single HTML file using `scripts/bundle-artifact.sh`
4. Share the HTML file with the user (absolute path + open with the `browser` plugin)
5. (Optional) Test the app in the browser

**Stack**: React 18 + TypeScript + Vite + Parcel (bundling) + Tailwind CSS + shadcn/ui

## Style de travail (code mode)

- The init → develop → bundle steps are sequential (each depends on the previous), so run them one `bash` at a time; but batch the independent reads (`read_file` of generated sources) and the final `browser.open` + any `web_search` lookups together in one block.
- Do edits with `edit` on exact strings already read; keep large generated files on disk and grep/`read_file` with `offset`/`limit` instead of re-reading whole files. Return only the absolute path of `bundle.html` to the user.

## Design & Style Guidelines

VERY IMPORTANT: To avoid what is often referred to as "AI slop", avoid using excessive centered layouts, purple gradients, uniform rounded corners, and Inter font.

## Quick Start

### Step 1: Initialize Project

Run the initialization script (via git-bash) to create a new React project:
```bash
bash scripts/init-artifact.sh <project-name>
cd <project-name>
```

This creates a fully configured project with:
- ✅ React + TypeScript (via Vite)
- ✅ Tailwind CSS 3.4.1 with shadcn/ui theming system
- ✅ Path aliases (`@/`) configured
- ✅ 40+ shadcn/ui components pre-installed
- ✅ All Radix UI dependencies included
- ✅ Parcel configured for bundling (via .parcelrc)
- ✅ Node 18+ compatibility (auto-detects and pins Vite version)

### Step 2: Develop Your App

To build the app, edit the generated files with `write_file`/`edit`. See **Common Development Tasks** below for guidance.

### Step 3: Bundle to Single HTML File

To bundle the React app into a single self-contained HTML file (run via git-bash):
```bash
bash scripts/bundle-artifact.sh
```

This creates `bundle.html` - a self-contained HTML file with all JavaScript, CSS, and dependencies inlined, written into the project directory.

**Requirements**: Your project must have an `index.html` in the root directory.

**What the script does**:
- Installs bundling dependencies (parcel, @parcel/config-default, parcel-resolver-tspaths, html-inline)
- Creates `.parcelrc` config with path alias support
- Builds with Parcel (no source maps)
- Inlines all assets into single HTML using html-inline

### Step 4: Share the HTML File with the User

Finally, give the user the absolute path of the bundled HTML file and open it with the `browser` plugin so they can view it.

### Step 5: Testing/Visualizing the App (Optional)

Note: This is a completely optional step. Only perform if necessary or requested.

To test/visualize the app, open the generated HTML file with the `browser` plugin. In general, avoid testing the app upfront as it adds latency between the request and when the finished app can be seen. Test later, after presenting it, if requested or if issues arise.

## Reference

- **shadcn/ui components**: https://ui.shadcn.com/docs/components (load with the `web_search` connector or the `browser` plugin)
