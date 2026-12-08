# skills

Pack de **53 skills** pour Mistral Vibe (format Agent Skills), prêt à déployer.

- `Vibe-Skills-Pack-2026-12-06.zip` — l'archive des skills (voir `MANIFEST.md` à l'intérieur du zip pour le détail des 53 skills)
- `DEPLOIEMENT.md` — consignes de déploiement : import en ligne dans Vibe (Contexte → Skills → Importer) ou installation en local dans `~/.vibe/skills/`
- `skills/` — les **55 skills extraits** : les 53 du pack + les 2 skills du registre en ligne ci-dessous, **retravaillés le 2026-12-08** (voir § « Rework 2026-12-08 »)

Récupération : `git pull`, puis suivre `DEPLOIEMENT.md`.

---

## Skills du registre en ligne (ajoutés individuellement le 2026-12-06)

- `skills/candidature-automation/` — campagne d'emails de candidature (TSSR, 3D modeling, générique tout métier), copié tel quel depuis le registre Vibe en ligne.
- `skills/notion-conventions/` — conventions de mise en forme Notion de TheSkell, copié tel quel depuis le registre Vibe en ligne.

> Ces 2 skills du registre ne sont PAS retravaillés (copiés tels quels depuis le cache registre, ne pas les rééditer à la main).

## Rework 2026-12-08 — « code mode » + optimisation tokens

Les 53 skills du pack ont été retravaillés dans `skills/` pour réduire la consommation de tokens et
adapter les skills au fonctionnement « code mode » (orchestration des appels outils via un seul
programme `run_typescript` plutôt qu'un appel par outil) :

- **Divulgation progressive** : tout `SKILL.md` > ~8 Ko éclaté — les sections longues (checklists,
  exemples, tableaux de référence, commandes) déplacées telles quelles dans `references/<sujet>.md`,
  corps réduit à l'essentiel (overview + workflow condensé + garde-fous de sécurité conservés en corps
  + pointeurs vers les références). 65 fichiers `references/` ajoutés, aucun fichier support supprimé.
- **Descriptions condensées** en purs déclencheurs de routing (≤ ~400 cars) quand elles dépassaient le seuil.
- **Section « Style de travail (code mode) »** ajoutée dans les skills multi-outils : batcher les appels
  indépendants dans UN seul `run_typescript` (`Promise.allSettled`), filtrer/agréguer dans le bac à sable,
  ne renvoyer au contexte que le résultat compact, rediriger les grosses sorties vers des fichiers.

**Résultats mesurés** (53 skills, `skills/` vs contenu du zip v1) :

| métrique | v1 (zip) | v3 (rework) | delta |
|---|---|---|---|
| corps SKILL.md (total) | 514 889 o (~128 722 t) | 253 375 o (~63 344 t) | **−50,8 %** |
| pire activation unitaire | skill-evals 34 645 o (~8 661 t) | docker-agent-deploy 8 526 o (~2 132 t) | **−75 %** |
| descriptions (coût permanent, toujours en contexte) | 22 567 cars (~5 642 t) | 17 040 cars (~4 260 t) | **−24,5 %** |

Validation : 53/53 frontmatter OK (name = dossier, clés autorisées, description 1–1024), 0 collision de
noms, 0 référence cassée, 0 fichier supprimé, UTF-8 propre, aucun résidu interdit.

**Rollback** : branche `backup/pre-code-mode-2026-12-08` = état du dépôt avant ce rework
(commit `2bc1f5d`). Pour revenir en arrière : `git checkout backup/pre-code-mode-2026-12-08 -- .` ou
recréer main à partir de cette branche.

## Processus (pour futures mises à jour / futurs skills)

- `PROCESSUS-CONVERSION.md` — pipeline de conversion des skills (Claude/archive → Vibe) : analyse, règles d'adaptation, validation, installation, pack.
- `PROCESSUS-OPTIMISATION-TOKENS.md` — audit et optimisation des tokens (divulgation progressive, éclatement des gros SKILL.md en `references/`), résultats mesurés, checklist pour futurs skills. Mis à jour le 2026-12-08 avec le rework code mode.
