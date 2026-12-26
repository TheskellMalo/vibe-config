---
name: context-economie
description: "Méthode mesurable pour réduire la consommation de contexte Vibe : sorties d'outils, délégation, activation des skills, compaction et audit. Ajout du 2026-12-21."
display_name: "Économie de contexte Vibe"
---

# Économie de contexte Vibe

Référence active depuis `~/.vibe/AGENTS.md`. Ne pas y copier de documents personnels ni de secrets.

## Mesure de référence (session 5b13c98b, 2026-12-21)

- Fenêtre : 1 048 576 tokens ; seuil automatique : 400 000 ; buffer au-dessus du seuil : 648 576.
- Compaction automatique observée : 397 866 tokens d'entrée pour le résumé, 5 092 tokens de sortie, puis 26 282 tokens d'entrée à l'appel suivant (−93,4 %).
- Avant compaction, répartition en **caractères** du dernier payload : conversation 978 904 (72,5 %), skills 299 179 (22,2 %), système 46 373 (3,4 %), outils 25 767 (1,9 %). Ces nombres ne sont pas des tokens ; Vibe estime la répartition en tokens à partir des caractères et de l'usage API.
- Deux corps de skills dominaient : `vibe:vibe` 104 446 caractères et `vibe-cli:cli` 94 178, soit 198 624 caractères.
- Le cumul de tokens additionne tous les appels ; le cache élevé ne mesure pas la taille du contexte courant.

## Règles opérationnelles

1. **Nouveau sujet = nouvelle session.** Pour une tâche longue, terminer par un résumé persistant et ouvrir un tour délimité plutôt que laisser croître un historique unique.
2. **Sorties d'outils minimales.** Utiliser `offset`/`limit`, des extractions Python/jq ciblées et des résumés. Ne jamais ramener brutalement un PDF, une image, un JSON ou un journal complet.
3. **Délégation compressée.** Confier les lectures longues à un sous-agent avec une sortie limitée aux faits, chemins, chiffres, citations et incertitudes. Le parent ne reçoit pas la copie brute.
4. **Skills sans double copie.** Les hooks `SkillActivation` et `SuperpowersActivation` injectent un pointeur court ; charger le corps avec l'outil natif `skill` avant d'agir. Si le catalogue de la session ne connaît pas la skill, utiliser le repli `read_file` vers le chemin absolu indiqué. Ne pas recopier le `SKILL.md` dans `additional_context`. L'activation est unique par session et le marqueur d'état ne prouve pas le chargement effectif ; après compaction ou refus, charger manuellement la skill ou ouvrir une nouvelle session.
5. **Persistance utile.** Sauvegarder l'état après chaque passe dans le scratchpad ou un knowledge pointer, puis faire un contrôle global unique plutôt que de nombreuses sondes.
6. **Configuration avec arbitrage.** Ne pas baisser globalement `thinking` ou le seuil de compaction sans mesurer l'impact qualité. Le seuil de 400 000 et le niveau `max` sont inchangés dans cette passe.
7. **Contournements environnement partagés.** Tout contournement découvert en cours de session (variable d'environnement, binaire, version, module absent) est consigné immédiatement dans le brief partagé des sous-agents ET remonté ici. Exemple mesuré (2026-12-24) : sous Vibe Desktop Linux, `pdftotext` et `soffice` échouent (`GLIBCXX_3.4.32 not found`, libstdc++ embarqué de l'app) ; contournement : `LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu <commande>`. Non partagé dans le brief, ce contournement a coûté à une sous-session un parsing PDF position par position évitable. Autres exemples utiles : pas d'`openpyxl` ni `pip` → parser le xlsx en `zipfile` + XML ; `pdftotext` perd le glyphe € du PDF source → restauration contextuelle requise.
8. **Sortie compressée des sous-agents.** Consigne standard : « réponse finale ≤ 10 lignes (fait / bloqué / prochaine étape / doutes ouverts) ; tout le détail dans les fichiers de travail (commentaires d'autocontrôle) ». Mesuré le 2026-12-24 : 8 rapports verbeux ≈ 40 Ko remontés dans le contexte parent (~10–12k tokens évitables), détail déjà présent dans les fichiers.
9. **Brief multi-agents.** Le prompt de chaque sous-agent = « lis le BRIEF » + spécificités du lot uniquement (ne pas répéter les règles communes). Le BRIEF comporte une section « Environnement » (règle 7), le découpage des lots avec chemins exacts, et les consignes de sortie (règle 8). Modèle réutilisable : `brief-multi-agents-modele.md` (ce dossier).
10. **Hygiène des artefacts et de la vérification.** Noms de fichiers normalisés dès la génération (NFKD → ASCII, pas de mojibake — une passe de renommage a coûté 2–3 allers-retours le 2026-12-24) ; scripts passés au `py_compile` + test sur échantillon avant exécution ; motifs de contrôle excluant les faux positifs connus (ex. « M » majuscule = millions, pas des € manquants) ; rapports de contrôle écrits dans un fichier, le parent ne lit que le résumé (rappelle la règle 5).

## Changements liés (2026-12-21)

- `hooks/tools/skill_activation.py` : ne lit plus le corps du skill ; émet une directive courte vers l'outil natif, avec repli `read_file` et activation unique par session.
- `hooks/tools/superpowers_activation.py` : même mécanisme pour `using-superpowers-vibe`.
- La tentative de réactivation explicite par analyse de langage naturel a été **retirée après audit** : elle créait des ambiguïtés et des faux positifs. Le comportement final reste simple et prévisible : une activation par session, avec chargement manuel ou nouvelle session après refus/compaction.
- `hooks/tools/config_guard.py` : recherche aussi le binaire `vibe` Linux/macOS via `shutil.which`, au lieu de ne chercher que `vibe.exe`.
- `hooks.toml`, `hooks-windows-wsl.toml` et `hooks/README.md` : descriptions alignées sur ce fonctionnement.
- `AGENTS.md` et `knowledge/vibe-methode-optimisation/KNOWLEDGE.md` : pointeurs vers cette procédure.
- Backups conservés par suffixe `.bak`, `.bak.2`, `.bak.3` selon les fichiers ; ne pas les supprimer sans confirmation.

## Vérification requise après modification

- Parser `config.toml` et `hooks.toml` avec `tomllib` ; compiler les scripts Python et valider les wrappers avec `bash -n`.
- Tester les hooks avec des payloads fictifs : déclencheur positif, déclencheur négatif, second appel sans réinjection, payload invalide fail-open.
- Vérifier que le pointeur est court, contient le nom de la skill, l'instruction d'appel à `skill` et le repli `read_file`, et ne contient pas le corps du `SKILL.md` ; vérifier aussi que le second appel ordinaire ne réinjecte pas.
- Exécuter ConfigGuard sur un payload fictif et comparer toute erreur à la baseline.
- Les changements de `hooks.toml` s'appliquent à une nouvelle session ; ne pas prétendre qu'une session déjà ouverte a rechargé sa configuration sans preuve.
- Audit final : diff de chaque fichier contre son backup, liste des fichiers créés/modifiés, vérification qu'aucun secret ni document personnel n'a été écrit dans les tests.

## Preuves de la passe du 2026-12-21

- Tests fictifs directs finaux : **17/17 conformes** — pointeurs caveman/art/fiscal avec repli `read_file` et sans corps, second appel ordinaire sans réinjection, désactivation caveman sans réactivation automatique, cas négatifs « pas »/« calculatrice », superpowers, mauvais événement et payload invalide fail-open, ConfigGuard sans alerte.
- Pointeurs finaux mesurés : 378 caractères pour `caveman-vibe`, 414 pour `analyse-dossiers-fiscaux`, 488 pour `using-superpowers-vibe`, avec repli `read_file`. Contre les backups, les injections de test passent de 2 661 à 378 (−85,8 %), de 8 370 à 414 (−95,1 %) et de 3 897 à 488 (−87,5 %). Ce sont des mesures de hook, pas une estimation d'économie totale de session.
- Tests headless réels, prompts fictifs : sessions `b05a1dd0-fef3-1da3-0501-2399428f93ff`, `eb1002a5-24f7-0f13-20e3-de238a62b5bb`, `cb530d14-5e0c-9fb5-288e-6adc51d36b21`, `9bf26ac1-305a-9680-4423-dad84c5b9f4c`, `b40b4133-2bc3-416f-627a-12729dc4dd86`, `fa8d552c-1b43-02de-80b0-ba97b0b82e9e` et `f0145262-c8b4-81a7-a3d8-b44c380e81ae` (ce dernier après les correctifs finaux), sortie `OK`, code 0. Les journaux montrent les appels natifs `skill.read` pour `using-superpowers-vibe`, `caveman-vibe` et `analyse-dossiers-fiscaux`, sans corps dans les marqueurs d'activation. Le test fiscal prouve que la skill est disponible dans une session neuve ; le refus observé dans le sous-agent d'audit était propre à son catalogue, d'où le repli `read_file` ajouté.
- `tomllib` sur `config.toml`, `hooks.toml` et `hooks-windows-wsl.toml`, `py_compile`, `bash -n`, ConfigGuard et `vibe config schema` : code 0. Après correctif, `load_schema()` charge bien le schéma sous Linux (cache de 86 972 octets). Le module Python `jsonschema` est absent : la validation JSON Schema complète n'a pas été exécutée ; ne pas la présenter comme réussie.
- Les sept sessions headless sont conservées comme preuves de test ; elles ne contiennent que des prompts fictifs.
- Limite acceptée et documentée : le marqueur d'activation ne prouve pas le chargement effectif et ne réinjecte pas après compaction. Après un refus ou une compaction, charger manuellement la skill avec l'outil natif ou `read_file`, ou ouvrir une nouvelle session. Les descriptions de `hooks.toml` nécessitent une nouvelle session ; les wrappers réexécutent les scripts Python à chaque tour.
- **Audit indépendant final** : aucune régression introduite reproduite sur 9 séquences SkillActivation et 2 SuperpowersActivation ; `TRIGGERS` et `DEACTIVATE` sont identiques aux backups. Limite **héritée**, non corrigée dans cette passe : un trigger lexical peut encore s'activer malgré une négation explicite (`Ne charge pas caveman-vibe`) ; le backup produisait déjà la même activation, avec le corps complet au lieu du pointeur.

## Audit de session du 2026-12-24 (reconstruction du manifeste, session `a9239f52`) et limite de mesure

Audit tokens demandé par Arnaud sur une session à 8 sous-agents parallèles (reconstruction intégrale d'un manifeste de 883 Ko + vue HTML). Méthode : mesures exactes en octets (fichiers lus/écrits, artefacts) + estimations tokens étiquetées (ratio ~3,5–4 caractères/token pour du français technique). Enseignements intégrés aux règles 7–10 ci-dessus ; modèle de brief : `brief-multi-agents-modele.md`.

**Limite de mesure documentée** : les logs locaux n'exposent pas l'usage tokens par requête — `~/.vibe/logs/vibe.log` sans lignes d'usage, `get_goal` null hors goal, `~/.vibe/logs/session/unified/` vide, blobs de `logs/session/plugins/blobs/` = corps de skills (pas des journaux API). Pour un audit tokens chiffré exact : créer un goal avec budget token (lu via `get_goal`) ou utiliser l'usage API. En l'état, les audits en octets + ratio caractères/token restent des **estimations étiquetées, pas des mesures** — ne pas les présenter comme des chiffres API.

## Audit de session du 2026-12-26 (diagnostic pavé XPS 9575, session `2c7778ce`)

Leçons qualitatives (pas de mesure tokens — voir « Limite de mesure documentée » ci-dessus) :

- **Routage absent avant traitement** : demande traitée entièrement inline sur le modèle actif, sans `model-router` ni délégation. La phase volume (balayage de 103 boots `journalctl`, sorties de centaines de lignes ramenées dans le contexte principal) aurait dû partir en sous-agent `budget`/`quick` à sortie compressée — la règle existait déjà dans `~/.vibe/AGENTS.md` (« Délègue les lectures longues »). Correctifs appliqués : section « Routage des modèles » élargie à tout traitement, inline compris ; borne de ~50 lignes ajoutée dans « Économie de contexte ».
- **Élévation root découverte tardivement** : deux échecs (`sudo` sans terminal, authentification fprintd capricieuse) avant le basculement sur `pkexec` (fenêtre Polkit). Correctif appliqué : section « Actions root sous Vibe Desktop » ajoutée dans `~/.vibe/AGENTS.md`.
- **Conservé** : hypothèse formulée sur preuves (timeline des versions de noyau par boot) puis test décisif à variable unique (cold boot sur noyau 7.3.10) préparé avant tout correctif.
