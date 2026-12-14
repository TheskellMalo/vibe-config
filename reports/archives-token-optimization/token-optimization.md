# Token Optimization — mémoire

Hook actif : `Token Optimization` (pre_agent) dans `~/.vibe/hooks.toml`.
Il bloque les demandes de type « audit rétrospectif complet / interroger tous les
sous-agents / reprendre la conversation depuis le début / lister toutes les actions /
analyser toutes les conversations » et affiche la raison du blocage. La maintenance du
hook lui-même n'est pas bloquée.

**Source unique des patterns** : `patterns.txt` vit dans le dépôt `vibe-config`
(`hooks/patterns.txt`) et est déployé vers `~/.vibe/hooks/patterns.txt` par
`scripts/import-vibe-config.*` ; le hook le lit à chaque message, avec fallback
embarqué hors-ligne. L'ancien dépôt `vibe-token-optimization` a été fusionné ici le
2026-12-09 (son hot-reload n'a jamais fonctionné : dépôt privé, fetch anonyme 404).

## Analyse mesurée des conversations (2026-12-07, dossier `G:\Projet\Discussion`)

Outil (retiré le 2026-12-14 avec le clone local du dépôt `vibe-config`) : `tools/analyze-journals.js` (parse
tous les journals Vibe de `~/.vibe/logs/session/unified/*/journal/*.jsonl`). Rapport
complet : `reports/2026-12-07-analyse-conversations-discussion.md` (dépôt
`vibe-config`).

Chiffres clés (34 sessions dont 20 sous-agents, 562 appels LLM, 23 messages utilisateur) :

- **37,3 M tokens au total** : 36,8 M en input, 33,9 M en cache (taux de cache 48,0 %),
  0,54 M en output, 0,22 M en reasoning. → le coût vient du **contexte (input)**, pas des réponses.
- **1 129 appels d'outils** : `read_file` 435 (38,5 %), `bash` 338 (29,9 %), `edit` 153 (13,6 %),
  `write_file` 121 (10,7 %). 1 148 résultats d'outils = 8,1 Mo versés dans le contexte (moy. 7,1 Ko).
- **58 sorties tronquées**, dont 4 > 80 Ko — jusqu'à **546 Ko** d'un seul coup (listing récursif
  de `.work`), soit ~130 k tokens partis dans le contexte d'un seul tool call.
- **84 commandes en échec** (rc ≠ 0), presque toutes des fautes de dialecte PowerShell
  (`ls -la`, `2>/dev/null`, `head`, `python` = stub WindowsApps, `List`) → chacune coûte
  un appel LLM complet + la sortie d'erreur.
- **Relectures croisées** : mêmes fichiers relus jusqu'à 6× entre sessions (SKILL.md de
  pdf-viewer, etc.), appels API GitHub identiques répétés 3–4×, script `node` relancé 2×
  après troncature de sortie.
- Session la plus lourde : **280 k tokens d'input max** (migration du pack de skills).
- **9 sous-agents** sollicités pour un « audit rétrospectif » du même projet (Blender
  RizomUV bridge) — redondance déjà centralisée ci-dessous.

## Ce qui a marché concrètement (projet rizom_bridge, 2026-12-04)

- Tests headless réels (`blender -b --python test_bridge.py`) à chaque itération :
  preuve immédiate, aucune supposition. 19 → 26 → 28 checks, toujours ALL_OK.
- Un seul agent de recherche à la fois, question ciblée, résultat directement utilisé
  (API Blender 4.5 via source C++ officiel ; registre Rizom-Lab).
- Patchs appliqués immédiatement après un audit, puis re-test ciblé (pas de re-test complet).
- Conversion extension (manifest TOML) + archive testée de bout en bout **une seule fois**,
  dans le workflow final (zip → extraire → poser le dossier dans extensions/user_default).
- Log live (`live_log.py` exécuté dans le Blender ouvert de l'utilisateur) pour voir
  en direct ce qu'il fait (sélections, clics Send/Get, exe auto-détecté).

## Règles ajoutées (2026-12-07, mesurées sur les conversations)

1. **Compute instead of read** : ne jamais verser un listing récursif / dump brut dans le
   contexte → rediriger vers un fichier (`| Out-File`) puis compter/filtrer, ou calculer
   dans `run_typescript` et ne retourner que le résultat. Plafond : aucune sortie > ~80 Ko.
2. **Dialecte PowerShell sur Windows** : pas de `ls -la`, `2>/dev/null`, `head`, `cat`,
   `python` (stub Store) → `Get-ChildItem`/`Select-Object`/`Select-String`, `node` pour
   les scripts. Chaque commande échouée = 1 appel LLM gaspillé (84 observés).
3. **Pas de relecture** : `read_file` = 38,5 % des appels. Lire avec `offset`/`limit`, grep
   d'abord ; ne pas relire un fichier déjà en contexte ; centraliser les bilans ici plutôt
   que de faire relire les mêmes SKILL.md par 6 sessions.
4. **Pas de ré-exécution** : ne pas relancer un script/une commande dont on a déjà le
   résultat → mettre en cache dans le scratchpad. Batcher les appels indépendants en un
   seul bloc.
5. **Délégation ciblée** : un seul sous-agent par question ; ne pas redemander un audit
   rétrospectif déjà centralisé ici.

## À éviter

- Plusieurs vagues d'audits sur le même code : 3 vagues faites (code-reviewer ;
  audit-glm + audit-deepseek ; audit-fonctionnel-glm + audit-package-deepseek) →
  mêmes correctifs retrouvés. Une vague + les tests headless suffisent.
- « Interroger tous les sous-agents pour leur bilan » → bilan déjà centralisé ici.
- « Reprendre la conversation depuis le début » / « liste toutes tes actions » /
  « analyse toutes les conversations » → rejouer l'historique = pur coût, aucune
  information nouvelle (le rapport d'analyse existe dans `reports/` du dépôt
`vibe-config`).
- Re-synchroniser le dossier d'installation (addons/extensions) après chaque micro-édition
  → un seul sync à la fin de la série d'éditions.
- Tester les deux formats de zip (manifest à la racine vs dossier englobant) →
  un seul suffit, selon le workflow choisi (ici : dossier posé dans user_default).
- Relire le même fichier par 4+ agents différents.
- Les hypothèses non vérifiées (« un dossier avec un espace ne marche pas ») →
  vérifier en headless d'abord (résultat : en 4.5 ça marche, mais déconseillé).

## Cas de redondance relevés (à ne pas refaire)

1. 9 sous-agents lancés au total, dont 5 sur l'audit du même code (redondance entre vagues).
2. 2 formats d'archive zip testés (racine vs dossier englobant).
3. Plusieurs re-sync du dossier d'installation entre les éditions.
4. Watcher background relancé plusieurs fois après des rewinds.
5. Re-vérification du manifest par `extension validate` après chaque micro-edit du TOML.
6. (2026-12-07) Appels API GitHub identiques répétés 3–4× dans une même session ; mêmes
   fichiers relus jusqu'à 6× entre sessions ; grosse sortie de 546 Ko versée dans le
   contexte puis tronquée ; 84 commandes bash/PowerShell en échec pour fautes de dialecte.

## TokenOPT (2026-12-14) — portage Vibe de JuliusBrussee/caveman

Deux hooks complètent ce hook, sous le nom **TokenOPT** (doc : `tokenopt.md`) :

- `TokenOPT Voice` (pre_agent) : injecte à chaque tour les règles de voix caveman
  (réponse d'abord, payload verbatim, pas de fioritures) selon le mode
  (`hooks/.tokenopt-mode` : full défaut / ultra / off ; « stop tokenopt », « ultra »).
  Remplace l'ancien hook « Concise Responses » (même règle TheSkell, version complète).
- `TokenOPT Trim` (post_tool) : compresse toute sortie d'outil > 4000 caractères
  (tête + erreurs/warnings/rc!=0/chemins + queue) → **-42,8 % mesuré** sur les journals
  de cette machine (voir `reports/2026-12-14-tokenopt-tests.md`). Skill manuel :
  `~/.vibe/skills/tokenopt/` (`/tokenopt`).

## Règle d'or

Avant toute grosse demande (audit, multi-agents, rétrospective, analyse d'historique) :
se demander si l'information existe déjà. Si oui → lire le résumé existant
(ce fichier, `reports/` du dépôt `vibe-config`), ne pas refaire la boucle.
