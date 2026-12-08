# Description Optimization — détail

Déplacé depuis le corps du SKILL.md. La boucle elle-même est dans
`references/vibe-runner.md` (section "Description optimization loop (trigger evals)") ;
ce fichier garde la génération et la revue du jeu de requêtes de déclenchement.

The `description` field in SKILL.md frontmatter is the primary mechanism that determines
whether the agent invokes a skill. After creating or improving a skill, offer to optimize the
description for better triggering accuracy.

## Step 1: Generate trigger eval queries

Create 20 eval queries — a mix of should-trigger and should-not-trigger. Save as JSON:

```json
[
  {"query": "the user prompt", "should_trigger": true},
  {"query": "another prompt", "should_trigger": false}
]
```

The queries must be realistic and something a Vibe user would actually type. Not abstract
requests, but requests that are concrete and specific and have a good amount of detail. For
instance, file paths, personal context about the user's job or situation, column names and
values, company names, URLs. A little bit of backstory. Some might be in lowercase or contain
abbreviations or typos or casual speech. Use a mix of different lengths, and focus on edge
cases rather than making them clear-cut (the user will get a chance to sign off on them).

Bad: `"Format this data"`, `"Extract text from PDF"`, `"Create a chart"`

Good: `"ok so my boss just sent me this xlsx file (its in my downloads, called something like
'Q4 sales final FINAL v2.xlsx') and she wants me to add a column that shows the profit margin
as a percentage. The revenue is in column C and costs are in column D i think"`

For the **should-trigger** queries (8-10), think about coverage. You want different phrasings
of the same intent — some formal, some casual. Include cases where the user doesn't explicitly
name the skill or file type but clearly needs it. Throw in some uncommon use cases and cases
where this skill competes with another but should win.

For the **should-not-trigger** queries (8-10), the most valuable ones are the near-misses —
queries that share keywords or concepts with the skill but actually need something different.
Think adjacent domains, ambiguous phrasing where a naive keyword match would trigger but
shouldn't, and cases where the query touches on something the skill does but in a context where
another tool is more appropriate.

The key thing to avoid: don't make should-not-trigger queries obviously irrelevant. "Write a
fibonacci function" as a negative test for a PDF skill is too easy — it doesn't test anything.
The negative cases should be genuinely tricky.

## Step 2: Review with user

Present the eval set to the user for review using the HTML template:

1. Read the template from `assets/eval_review.html`
2. Replace the placeholders (with `run_typescript` or PowerShell — no hand editing of big JSON):

   - `__EVAL_DATA_PLACEHOLDER__` → the JSON array of eval items (no quotes around it — it's a JS variable assignment)
   - `__SKILL_NAME_PLACEHOLDER__` → the skill's name
   - `__SKILL_DESCRIPTION_PLACEHOLDER__` → the skill's current description

3. Write the result into the workspace (e.g. `<workspace>\eval_review_<skill-name>.html` — not a
   temp dir) and open it with `browser.open`
4. The user can edit queries, toggle should-trigger, add/remove entries, then click "Export Eval Set"
5. The file downloads to the browser's Downloads folder as `eval_set.json` — ask the user to move
   it into the workspace (or tell you its path), then read it with `read_file`

This step matters — bad eval queries lead to bad descriptions. Alternative without any HTML:
present the 20 queries with `ask_user_question` and write `eval_set.json` directly with `write_file`.

## Step 3: Run the optimization loop

Tell the user: "This will take some time — each query is a real model run. I'll iterate and
report scores as I go." Get explicit consent first (see Guardrails in SKILL.md), then run the
loop described in `references/vibe-runner.md`:

- Split the eval set into 60% train and 40% held-out test.
- For each query, start a session with the skill available (the skill is installed under
  `~/.vibe/skills/`, so a session sees it in its available skills) and run the query 3 times to
  get a reliable trigger rate; read the session back with `read_session` and detect whether the
  `skill` tool (or `/<name>`) was invoked. A trigger rate ≥ 0.5 counts as triggered.
- Run an "improver" session that receives the scores and history and returns a
  `<new_description>` block; evaluate each new description on both train and test, iterating up
  to 5 times.
- Select `best_description` by **test** score rather than train score to avoid overfitting.
- If a `vibe` CLI is installed on the machine, `vibe -p` is an option for the one-shot runs; it
  is never required.

While the loop runs, give the user periodic updates: which iteration it's on and what the scores
look like.

## How skill triggering works

Understanding the triggering mechanism helps design better eval queries. Skills appear in the
agent's list of available skills with their name + description, and the agent decides whether to
consult a skill based on that description. The important thing to know is that the agent only
consults skills for tasks it can't easily handle on its own — simple, one-step queries like
"read this PDF" may not trigger a skill even if the description matches perfectly, because the
agent can handle them directly with basic tools. Complex, multi-step, or specialized queries
reliably trigger skills when the description matches.

This means your eval queries should be substantive enough that the agent would actually benefit
from consulting a skill. Simple queries like "read file X" are poor test cases — they won't
trigger skills regardless of description quality.

## Step 4: Apply the result

Take `best_description` and update the skill's SKILL.md frontmatter with `edit`. Show the user
before/after and report the scores.
