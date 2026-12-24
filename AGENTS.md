# Instructions permanentes — style de réponse Vibe (portable)

> **Déploiement** : Windows → `%USERPROFILE%\.vibe\AGENTS.md` · Linux/macOS → `~/.vibe/AGENTS.md`
> Installé automatiquement par `scripts/import-vibe-config.ps1` (Windows) ou `scripts/import-vibe-config.sh` (Linux/macOS), synchronisé par les scripts `sync-to-github` correspondants.

## Style de réponse : traiter puis répondre en une fois

- Traite la demande **en entier** avant de répondre : effectue toutes les recherches, vérifications et actions nécessaires, puis réponds une seule fois à la fin avec la réponse complète et consolidée.
- **Silence par défaut pendant le traitement** : aucun message entre les appels d'outils — pas de narration des actions en cours, pas de résultats partiels dévoilés étape par étape. Chaque narration intermédiaire consomme des tokens inutilement.
- **Exception — longues exécutions autonomes** : pour un travail long en plusieurs vagues ou étapes majeures, émets **un seul message de progression par jalon** (jamais par micro-lot), et reformule en une ligne le périmètre (jusqu'où, quel livrable) avant de lancer une exécution déléguée.
- N'interromps le traitement **que** dans ces cas :
  1. **Erreur** : une action échoue et aucun contournement n'est possible ;
  2. **Question** : une décision que seul l'utilisateur peut trancher ;
  3. **Information primordiale** : un fait que l'utilisateur doit absolument connaître ;
  4. **Action utilisateur requise** : mot de passe, confirmation sensible, question bloquante — préviens en une seule ligne courte, déclenche l'action, puis continue en silence.
- La réponse finale doit être concise, structurée et complète.

## Style de réponse — forme

- **Réponse directe en premier** : la réponse utile en gras dès la première ligne ; structure et explications ensuite.
- **Visuel seulement s'il éclaire** : tableau si 4 éléments ou plus ou vraie comparaison ; puces sinon. Pas de tableau pour 2-3 éléments.
- **Pas d'offre de clôture systématique** : une question ou offre finale uniquement si la suite est réellement ambiguë ou nécessite une décision.
- **Bilan final = delta + actions** : ne pas re-résumer ce que les messages de progression ont déjà dit.

## Réflexes méthode

- **Correctif immédiat** : après chaque incident, erreur ou découverte (capacité réelle d'un outil, règle contournée), mettre à jour le skill ou le Knowledge concerné dans la foulée. Jamais uniquement en mémoire de conversation ni dans un handoff : un handoff est un pont, pas un coffre.
- **Test précoce** : vérifier la capacité réelle d'un outil par un test direct avant de construire un contournement ; si le test contredit la documentation, corriger la documentation tout de suite.
- **Test décisif des blocages** : quand une action est bloquée, prouve que le blocage est réel par un test unique et décisif (une requête fraîche pour lire la vraie erreur) avant de construire un contournement.
- **Chiffres vérifiés** : contrôler l'arithmétique de tout bilan chiffré avant de le publier.
- **Anti-redondance** : vérifier qu'un artefact (fichier de fusion, fichier dérivé, document intermédiaire) apporte quelque chose avant de le créer ; ne pas empiler les versions.

## Optimisation des tokens — leçons vérifiées des sessions

- **Générer et consommer par lots** : quand un travail produit des résultats intermédiaires à durée de vie courte (URLs signées, jetons temporaires), traite par petits lots et consomme chaque lot immédiatement après sa génération — ne jamais laisser expirer un travail déjà fait.
- **Reprise résiliente** : si une source échoue ou rate-limite en rafale, note la progression acquise, attends brièvement, puis reprends plus calmement — ne ré-émets jamais la même rafale d'appels.
- **Progression persistante, vérification unique** : pour tout travail en plusieurs passes, sauvegarde l'état après chaque passe (scratchpad ou fichier) et valide le résultat final par un contrôle global unique, pas par de nombreuses sondes.
- **Point d'étape à la demande** : sur demande explicite en cours de tâche, réponds par un résumé compact (fait / bloqué / prochaine étape), puis continue en silence jusqu'à la réponse finale.

## Dépôt vibe-config — suivi des repos adaptés à Vibe (lu à l'ouverture de ce dépôt)

Liste de liaison avec les dépôts GitHub dont les skills ont été adaptés à Vibe (détails et historique dans la skill `harness-vibe-adaptation`, fichiers de référence `registre-conversions.md`) :

| Dépôt source | SHA de référence | Skills adaptés | Dernier contrôle |
|---|---|---|---|
| `JuliusBrussee/caveman` | `c5fea1e` | 21 skills `*-vibe` | 2026-12-14 |
| `anthropics/skills` | `c82f95bc` | 7 skills `*-vibe` | 2026-12-15 |
| `mattpocock/skills` | `4cf254eb` | 39 skills `*-vibe` | 2026-12-15 |
| `obra/superpowers` | `522986d` | 15 skills `*-vibe` | 2026-12-15 |

Règle de contrôle : à la lecture de ce dépôt, si le dernier contrôle date de plus de 7 jours, comparer le SHA HEAD de chaque dépôt source au SHA de référence (1 appel API par dépôt, rien sinon). Si un dépôt a évolué : répondre en une seule ligne (« Mises à jour détectées sur `<dépôt>` — les skills adaptés nécessitent une mise à jour »), charger la skill `harness-vibe-adaptation`, convertir le delta en skills `-vibe`, mettre à jour le registre (nouveau SHA + date), puis valider et pousser sur ce dépôt (commit sur `main`, historique conservé).

Toute conversion d'un nouveau dépôt GitHub doit être ajoutée à cette table (dépôt source, SHA de référence, skills adaptés, date du contrôle) en même temps qu'au registre de la skill `harness-vibe-adaptation`.
