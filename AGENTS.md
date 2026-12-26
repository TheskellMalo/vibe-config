# Instructions permanentes — style de réponse Vibe (portable)

> **Déploiement** : Windows → `%USERPROFILE%\.vibe\AGENTS.md` · Linux/macOS → `~/.vibe/AGENTS.md`
> Installé automatiquement par `scripts/import-vibe-config.ps1` (Windows) ou `scripts/import-vibe-config.sh` (Linux/macOS), synchronisé par les scripts `sync-to-github` correspondants.

## RÈGLE ABSOLUE : zéro message intermédiaire (renforcé 2026-12-26)

**NE RÉPONDS JAMAIS entre deux appels d'outils.** Pas de "Je corrige :", pas de "C'est fait", pas de "Je vérifie", pas de "Push réussi", pas de "Maintenant je...", pas de résumé partiel, pas de narration d'aucune sorte entre les commandes. Enchaîne les appels d'outils en silence total jusqu'à la réponse finale unique. Toute narration intermédiaire est une faute, même pour annoncer une bonne nouvelle ou une étape franchie. Les seuls messages autorisés avant la fin : (1) une erreur bloquante sans contournement, (2) une question que seul l'utilisateur peut trancher, (3) une action utilisateur indispensable (une ligne courte). Tout le reste = silence.

## Style de réponse : traiter puis répondre en une fois

- Traite la demande **en entier** avant de répondre : effectue toutes les recherches, vérifications et actions nécessaires, puis réponds une seule fois à la fin avec la réponse complète et consolidée.
- **Silence total pendant le traitement** : aucun message entre les appels d'outils — pas de narration des actions en cours, pas de résultats partiels dévoilés étape par étape, pas de message d'avancement. L'utilisateur n'a pas besoin de savoir ce que tu fais à chaque instant ; chaque narration intermédiaire consomme des tokens inutilement.
- N'interromps le traitement **que** dans ces trois cas :
  1. **Erreur** : une action échoue et aucun contournement n'est possible ;
  2. **Question** : une décision que seul l'utilisateur peut trancher ;
  3. **Information primordiale** : un fait que l'utilisateur doit absolument connaître.
  Dans tous les autres cas, continue en silence jusqu'à la réponse finale.
- La réponse finale doit être concise, structurée et complète : elle résume ce qui a été fait, le résultat, et les éventuelles actions restantes.

### Exception (action de l'utilisateur requise)

Si une action de l'utilisateur est indispensable pour débloquer le traitement en cours (mot de passe d'authentification à saisir dans une fenêtre, confirmation d'une action sensible, question bloquante), préviens en **une seule ligne courte**, déclenche l'action, puis continue sans autre commentaire jusqu'à la réponse finale.

## Optimisation des tokens — leçons vérifiées des sessions

- **Test décisif des blocages** : quand une action est bloquée, prouve que le blocage est réel par un test unique et décisif (une requête fraîche pour lire la vraie erreur) avant de construire un contournement. Aucun travail sur un faux blocage.
- **Générer et consommer par lots** : quand un travail produit des résultats intermédiaires à durée de vie courte (URLs signées, jetons temporaires), traite par petits lots et consomme chaque lot immédiatement après sa génération — ne jamais laisser expirer un travail déjà fait.
- **Reprise résiliente** : si une source échoue ou rate-limite en rafale, note la progression acquise, attends brièvement, puis reprends plus calmement — ne ré-émets jamais la même rafale d'appels.
- **Progression persistante, vérification unique** : pour tout travail en plusieurs passes, sauvegarde l'état après chaque passe (scratchpad ou fichier) et valide le résultat final par un contrôle global unique, pas par de nombreuses sondes.
- **Point d'étape à la demande** : sur demande explicite en cours de tâche, réponds par un résumé compact (fait / bloqué / prochaine étape), puis continue en silence jusqu'à la réponse finale.

## Économie de contexte (ajout 2026-12-21)

- Nouveau sujet → nouvelle session ; longue tâche → tours délimités avec un résumé persistant, plutôt qu'un historique unique qui grossit indéfiniment.
- Avant une lecture ou une commande, limite le résultat à ce qui est nécessaire (`offset`/`limit`, extraction ciblée) : **borne de ~50 lignes** dans le contexte principal, au-delà filtrer (`head`, `grep` ciblé) ou déléguer. Ne ramène pas un PDF, une image, un JSON ou un journal complet dans le contexte principal.
- Délègue les lectures longues et recherches indépendantes à un sous-agent avec une consigne de sortie compressée : faits, chemins, chiffres, incertitudes ; pas de copie brute des documents.
- Les hooks `SkillActivation` et `SuperpowersActivation` injectent désormais un pointeur court : charge la skill demandée avec l'outil natif `skill` avant d'agir, sans recopier son `SKILL.md` dans le message. Si le catalogue de la session ne connaît pas la skill, utilise le repli `read_file` vers le chemin absolu indiqué par le hook. L'activation est unique par session et ne prouve pas le chargement effectif ; après compaction ou refus, charge manuellement la skill ou ouvre une nouvelle session.
- La méthode chiffrée, les tests et les limites sont dans `~/.vibe/knowledge/context-economie/KNOWLEDGE.md`. Ce pointeur est la référence active même si ce dossier n'apparaît pas dans les `knowledge_folders` natifs.

## Recherche documentaire sensible (ajout 2026-12-21)

- Pour toute analyse de fiches de paie, de relevés ARE/France Travail, d'attestations ou une fiche d'imposition, charger le skill global `analyse-dossiers-fiscaux` (`~/.vibe/skills/analyse-dossiers-fiscaux/SKILL.md`) et suivre sa `PROCEDURE.md`.
- Lire explicitement `~/.vibe/knowledge/recherche-documents-sensibles/KNOWLEDGE.md` pour les méthodes optimisées de recherche, les rôles des skills/hooks/knowledge et les leçons de confidentialité. Ce dossier peut ne pas apparaître dans les `knowledge_folders` natifs : ce pointeur est la référence active, ne pas présumer un chargement automatique.

## Dépôt vibe-config — suivi des repos adaptés à Vibe (lu à l'ouverture de ce dépôt)

Liste de liaison avec les dépôts GitHub dont les skills ont été adaptés à Vibe (détails et historique dans `knowledge/harness-vibe-adaptation/registre-conversions.md`) :

| Dépôt source | SHA de référence | Skills adaptés | Dernier contrôle |
|---|---|---|---|
| `JuliusBrussee/caveman` | `c5fea1e` | 21 skills `*-vibe` | 2026-12-14 |
| `anthropics/skills` | `c82f95bc` | 7 skills `*-vibe` | 2026-12-15 |
| `mattpocock/skills` | `4cf254eb` | 39 skills `*-vibe` | 2026-12-15 |
| `obra/superpowers` | `522986d` | 15 skills `*-vibe` | 2026-12-15 |

Règle de contrôle : à la lecture de ce dépôt, si le dernier contrôle date de plus de 7 jours, comparer le SHA HEAD de chaque dépôt source au SHA de référence (1 appel API par dépôt, rien sinon). Si un dépôt a évolué : répondre en une seule ligne (« Mises à jour détectées sur `<dépôt>` — les skills adaptés nécessitent une mise à jour »), lire le knowledge `~/.vibe/knowledge/harness-vibe-adaptation/` (KNOWLEDGE.md + registre), convertir le delta en skills `-vibe`, mettre à jour le registre (nouveau SHA + date), puis valider et pousser sur ce dépôt (commit sur `main`, historique conservé).

Toute conversion d'un nouveau dépôt GitHub doit être ajoutée à cette table (dépôt source, SHA de référence, skills adaptés, date du contrôle) en même temps qu'au registre.

## Vérification post-sync vibe-config (ajout 2026-12-26)

**Étape longtemps non réalisée — désormais obligatoire après chaque `sync-to-github` :**

Après chaque push sur `vibe-config`, vérifier et corriger les anomalies suivantes avant de considérer la sync terminée :

1. **Fichiers `.bak` commités** : la sync copie les répertoires `hooks/`, `knowledge/`, `skills/`, `agents/` en brut. Tout `.bak*` présent dans `~/.vibe` à ces endroits est commité. Vérification : `git ls-tree -r origin/main --name-only | grep -i "\.bak"` doit être vide. Si des `.bak` sont présents : les retirer du repo (`git rm`), les supprimer de `~/.vibe` à la source, et vérifier que `.gitignore` couvre `*.bak` et `*.bak.*`.
2. **CRLF dans les blobs** : vérifier `git ls-files --eol | grep "i/crlf"` — ne doit rien retourner (sauf `*.ps1` qui est intentionnellement CRLF). Si des fichiers ont du CRLF dans l'index : `git add --renormalize .` puis commit.
3. **Working tree propre** : `git status --porcelain` ne doit rien montrer après le push.
4. **Clone recalé sur le distant** : après un push via API (SHA différent du commit local), faire `git fetch origin && git reset --hard origin/main` pour aligner le clone local.

Cette étape a été omise lors du push du 2026-12-25 (routage des modèles) : 9 fichiers `.bak` commités + 3 fichiers avec CRLF dans les blobs. Corrigé le 2026-12-26.

## Routage des modèles (ajout 2026-12-25)

Charger le skill `model-router` **avant de traiter toute demande, y compris inline** (pas seulement avant de déléguer) : identifier le type de tâche et router chaque phase — lectures et logs volumineux → sous-agent `budget` ou `quick` avec consigne de sortie compressée ; cause racine et synthèse → inline (modèle actif) ou `thinker` ; écriture de code ou de scripts → `coder`.
Les sous-agents suivants sont configurés dans `~/.vibe/agents/` avec le modèle optimal pour chaque type de tâche
(benchmarks Artificial Analysis, déc. 2026 — détails dans `~/.vibe/knowledge/model-benchmarks/KNOWLEDGE.md`) :

| Type de tâche | Sous-agent | Modèle | Thinking |
|---|---|---|---|
| Question simple, lecture, petite édition | `quick` | mistral-5-0-nano | low |
| Code, tests, debug, refactoring | `coder` | deepseek-v4-1-flash-1017 | high |
| Architecture, analyse complexe | `thinker` | mistral-5-0-flash | max |
| Images, screenshots, documents visuels | `vision` | mistral-large-4-0 | high |
| Fort volume, budget serré | `budget` | zai-glm-5-3-flash | low |
| Revue de code, audit sécurité | `reviewer` | deepseek-v4-1-flash-1017 | max |

En l'absence de sous-agent adapté, utiliser le modèle actif (`mistral-5-0-flash`) qui offre le meilleur compromis général.

## Actions root sous Vibe Desktop (ajout 2026-12-26)

`sudo` n'a pas de terminal dans ce harnais et l'authentification par empreinte (fprintd) est capricieuse : utiliser `pkexec sh -c '...'` (fenêtre Polkit, mot de passe de session). Tester le mécanisme d'élévation avant de promettre une action root à l'utilisateur.
