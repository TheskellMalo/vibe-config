---
name: superpowers-references
description: Références et porting guide du framework obra/superpowers adaptés à Vibe — équivalence des hooks SessionStart, porting vers un nouveau harness, et références citées par les skills (references/*.md). Adapté depuis obra/superpowers @ 522986d (hooks/, docs/porting-to-a-new-harness.md, skills/*/references/).
---

# Superpowers — Références et porting Vibe

Source : `obra/superpowers` @ `522986d`.

## Mécanisme d'activation original (Claude Code)

Le repo utilise un hook `SessionStart` (matcher: `startup|clear|compact`) défini dans `hooks/hooks.json` et exécuté par `hooks/session-start` (via `hooks/run-hook.cmd`). Ce hook injecte le contenu complet de `skills/using-superpowers/SKILL.md` dans le contexte à chaque démarrage de session, garantissant que l'agent connaît le système de skills.

### Équivalence Vibe créée

| Mécanisme original | Équivalence Vibe |
|---|---|
| Hook `SessionStart` (startup/clear/compact) injectant `using-superpowers` | Hook `pre_agent` **`SuperpowersActivation`** (`hooks/superpowers-activation.sh` + `hooks/tools/superpowers_activation.py`) qui injecte `using-superpowers-vibe` en `additional_context` une seule fois par session ; limite : pas de réinjection après compaction |
| `hooks/hooks.json` (config JSON des hooks) | `hooks.toml` / `hooks-linux.toml` (blocs `[[hooks]]`) |
| `hooks/run-hook.cmd` (runner Windows) | Non nécessaire — Vibe appelle directement le script shell |
| Plugin manifests (`.claude-plugin/`, `.opencode/`, `.hermes-plugin/`, `.pi/`) | Non applicables — Vibe a son propre système de skills |

**Limite connue (correction du 2026-12-18)** : `session_id` ne change pas lors d'une compaction et le payload `pre_agent` ne contient aucun marqueur fiable de compaction. La skill n'est donc pas réinjectée après `/compact` ou une compaction automatique. `/clear` crée une nouvelle session et réactive l'injection.

## Règle principale de superpowers (using-superpowers)

> Si tu penses qu'il y a même 1% de chance qu'une skill s'applique à ce que tu fais, tu DOIS la charger. Ce n'est pas négociable.

- Charger les skills pertinentes **avant** toute réponse ou action (y compris questions de clarification).
- Annoncer « Using [skill] to [purpose] » et suivre la skill exactement.
- Si plusieurs skills s'appliquent : les skills de processus d'abord (brainstorming, systematic-debugging), puis les skills d'implémentation.

## Red flags (pensées qui signifient STOP)

| Pensée | Réalité |
|---|---|
| « C'est juste une question simple » | Les questions sont des tâches. Vérifie les skills. |
| « J'ai besoin de plus de contexte d'abord » | La vérification des skills vient AVANT les questions de clarification. |
| « Laissez-moi explorer le codebase d'abord » | Les skills disent COMMENT explorer. Vérifie d'abord. |
| « Je peux vérifier git/fichiers rapidement » | Les fichiers n'ont pas le contexte de conversation. Vérifie les skills. |
| « Ce n'est pas grave, pas besoin de skill formelle » | Si une skill existe, utilise-la. |
| « Je me souviens de cette skill » | Les skills évoluent. Lis la version courante. |
| « La skill est overkill » | Les choses simples deviennent complexes. Utilise-la. |

## Porting vers Vibe (depuis docs/porting-to-a-new-harness.md)

Leçons du porting officiel de superpowers vers un nouveau harness :

1. **Le hook SessionStart est le cœur du système** — sans lui, les skills existent mais l'agent ne les utilise pas systématiquement. En Vibe, le hook `pre_agent` SuperpowersActivation joue ce rôle.
2. **Les références `references/*.md`** citées par les skills (ex: `references/branch-guard.md`, `references/preflight.md`, `references/fix-loop.md` dans subagent-driven-development) doivent être soit embarquées dans la skill Vibe, soit remplacées par des instructions explicites dans le SKILL.md.
3. **Les slash commands** (`/brainstorming`, `/write-plan`…) n'ont pas d'équivalent Vibe — elles deviennent des skills `*-vibe` auto-détectées par leur description.
4. **Le Skill tool** de Claude Code (`Skill tool with "nom"`) devient l'outil `skill` de Vibe (`skill("nom-vibe")`).
5. **Les subagents** (`Task tool`) deviennent des agents enfants Vibe (`tools.agents` / `start_session`).

## Références manquantes dans les skills converties

Plusieurs skills `*-vibe` d'obra/superpowers citent des fichiers `references/*.md` du repo upstream qui n'ont pas été embarqués. En l'état, ces références sont non résolubles. Solution : soit embarquer le contenu pertinent dans le SKILL.md, soit documenter explicitement que la référence vit dans le repo upstream `obra/superpowers @ 522986d`.

Skills concernées (citant `references/`) :
- `subagent-driven-development-vibe` → `references/preflight.md`, `references/fix-loop.md`, `references/final-review.md`, `references/resuming.md`, `references/branch-guard.md`
- `diagnosing-superpowers-vibe` → `references/github-issues.md`, `references/redaction-policy.md`, `references/context-safety.md`
- `using-git-worktrees-vibe` → références worktree
