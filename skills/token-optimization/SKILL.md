---
name: token-optimization
description: Techniques for minimizing token consumption and maximizing effective context use while working in Vibe. Load when a task involves large files, many files, long outputs, repeated reads, big reports, or when context feels saturated — and proactively at the start of any large multi-step task.
---

# Token Optimization in Vibe

Goal: keep the context window rich in *signal*, poor in *noise*. Apply these in order.

## 1. Progressive disclosure (skills & files)
- A skill's `description` is always in context; its body loads only on demand. Keep descriptions short and routing-focused ("load when…"), put detail in the body and in support files (`references/`, `scripts/`) referenced by relative path — read them with `read_file` only when needed.
- Don't load a skill twice in one session; don't load several skills for one task.
- Read big files with `offset`/`limit`, or `grep`/`Select-String` first to locate the relevant range, then read just that range.

## 2. Compute instead of read
- Use `run_typescript` for counting, filtering, grouping, aggregating, diffing, JSON/TOML parsing of local data — return only the small result, never the raw dump.
- Redirect heavy command output to a file (`... | Out-File` / `> file`) and read it in slices, or grep it, instead of letting megabytes of logs enter context.

## 3. Batch and parallelize
- Issue independent tool calls together in one block (they run concurrently). Never serialize calls that don't depend on each other.
- Ask all blocking questions at once with `ask_user_question` (multi-question), not one per turn.

## 4. Offload long-lived working notes
- Use the scratchpad (`unified_harness_scratchpad`) for drafts, intermediate findings, fetched data you'll need later — it survives compaction; the chat transcript does not.

## 5. Be frugal with re-reads and re-execution
- Don't re-read a file already in context; edit with `edit` using exact strings from what you already read.
- Don't re-run a command whose result you already have; cache derived values in the scratchpad.

## 6. Compaction hygiene
- After each phase, keep only: decisions made, file paths + line numbers, open questions, next step. Drop transcripts of tool output.
- Write durable state to disk (scratchpad or project files), not to the conversation.

## 7. Output discipline
- Reply concisely; quote only the lines that matter. Never paste full file contents unless asked.
- Prefer one decisive verification command over many small probes; combine checks with `&&` / `;`.

## 8. Delegate to shrink the main context
- Spawn a child agent (`tools.agents.spawn`) for self-contained subtasks (searches across many files, reviews, migrations): the child's transcript stays out of yours; you keep only its summary. Use it when a subtask would flood context.

## 9. Session lessons (general, from real blockers)
- **Never inline code in shell one-liners** (`node -e`, `powershell -Command`): quoting (`&&`, `||`, `"`, parentheses) breaks parsing and costs a full turn per failure. Write the script to a file first, run the file.
- **Never let a heavy output enter context**: redirect to a file, then grep/slice only the lines that matter. Applies to listings, logs, JSON dumps, outlines.
- **Grep before reading**: locate the range with `Select-String`/`grep`, then `read_file` only that range — never read a large file end-to-end twice.
- **Validate before overwriting a cache**: compute derived values (page counts, ref maps) into a temp file, compare, only then replace. A wrong cache costs a restore turn.
- **One verification pass per build/task**: a single script that prints the global verdict (counts, failures, key checks), not many small probes.
- **Images are expensive**: render only the one page that must be eyeballed; never re-read images already seen.
- **Reuse before recompute**: if a run's result is already known and nothing changed, don't re-run it.
- **Batch independent calls in one block; batch all blocking questions in one `ask_user_question`.**
