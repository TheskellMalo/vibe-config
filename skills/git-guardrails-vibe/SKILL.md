---
name: git-guardrails-vibe
description: Set up a Vibe pre_tool hook to block dangerous git commands (push, reset --hard, clean, branch -D, etc.) before they execute. Use when the user wants to prevent destructive git operations, add git safety hooks, or block git push/reset - converti pour Vibe depuis mattpocock/skills @ 4cf254eb8ad1036500595515332f8b3030c25cce.
---

> **Adaptation Vibe** : se charge à la demande (skill `git-guardrails-vibe`). Les références aux slash commands Claude Code, au Skill tool, aux hooks Claude, à `disable-model-invocation` sont sans équivalent Vibe : supprime-les ou adapte-les. Ici, les hooks Claude Code (`PreToolUse` dans `.claude/settings.json`) sont remplacés par les hooks Vibe (`pre_tool` dans `hooks.toml`).

# Setup Git Guardrails (Vibe)

Sets up a Vibe `pre_tool` hook that intercepts and blocks dangerous git commands before they execute.

## What Gets Blocked

- `git push` (all variants including `--force`)
- `git reset --hard`
- `git clean -f` / `git clean -fd`
- `git branch -D`
- `git checkout .` / `git restore .`

When blocked, the tool call is denied: the model sees `Tool '...' was denied by hook '...': <reason>` and does not have authority to run these commands.

## Steps

### 1. Ask scope

Ask the user: install for **this project only** (`<project>/.vibe/hooks.toml`, requires the folder to be trusted) or **all projects** (`~/.vibe/hooks.toml`)?

### 2. Create the hook script

Write the guard script, e.g. `.vibe/hooks/block-dangerous-git.sh` (project) or `~/.vibe/hooks/block-dangerous-git.sh` (global), and make it executable (`chmod +x` on POSIX; on Windows use the bash provided by the tool environment):

```bash
#!/bin/bash
# Lit le payload JSON du hook pre_tool sur stdin et bloque les commandes git dangereuses.
INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

DANGEROUS_PATTERNS=(
  "git push"
  "git reset --hard"
  "git clean -fd"
  "git clean -f"
  "git branch -D"
  "git checkout \."
  "git restore \."
  "push --force"
  "reset --hard"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    # Hook Vibe : exit 0 + JSON structuré sur stdout = décision "deny".
    # (stderr est réservé aux diagnostics, jamais parsé pour le contrôle.)
    printf '{"decision":"deny","reason":"BLOCKED: this git command matches a dangerous pattern (git guardrails). You do not have authority to run it."}\n'
    exit 0
  fi
done

exit 0
```

Rappel du contrat des hooks Vibe `pre_tool` : le payload JSON arrive sur stdin (`tool_name`, `tool_input`, ...); la décision se signale par **exit code + stdout** — exit 0 avec un objet JSON `{"decision":"deny","reason":"..."}` sur stdout bloque l'appel, exit 0 sans JSON laisse passer.

### 3. Register the hook in `hooks.toml`

Append a `[[hooks]]` entry to the appropriate `hooks.toml` (merge with existing content — don't overwrite other hooks):

**Project** (`<project>/.vibe/hooks.toml`):

```toml
[[hooks]]
name = "block-dangerous-git"
type = "pre_tool"
match = "re:bash|process_start"
strict = true
command = ".vibe/hooks/block-dangerous-git.sh"
```

**Global** (`~/.vibe/hooks.toml`):

```toml
[[hooks]]
name = "block-dangerous-git"
type = "pre_tool"
match = "re:bash|process_start"
strict = true
command = "~/.vibe/hooks/block-dangerous-git.sh"
```

- `match = "re:bash|process_start"` cible les outils shell (les noms d'outils sont matchés en glob fnmatch, ou en regex full-match avec le préfixe `re:`).
- `strict = true` escalade toute failure du hook en blocage.

### 4. Ask about customization

Ask if the user wants to add or remove any patterns from the blocked list. Edit the script accordingly.

### 5. Verify

Run a quick test:

```bash
echo '{"hook_event_name":"pre_tool","tool_name":"file_system.bash","tool_input":{"command":"git push origin main"}}' | <path-to-script>
```

Should print the `{"decision":"deny",...}` JSON (exit 0). A benign command like `git status` should print nothing and exit 0.
