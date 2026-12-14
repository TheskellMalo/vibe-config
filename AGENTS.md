# Instructions permanentes — style de réponse Vibe (portable)

> **Déploiement** : Windows → `%USERPROFILE%\.vibe\AGENTS.md` · Linux/macOS → `~/.vibe/AGENTS.md`
> Installé automatiquement par `scripts/import-vibe-config.ps1` (Windows) ou `scripts/import-vibe-config.sh` (Linux/macOS), synchronisé par les scripts `sync-to-github` correspondants.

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

> Ajouté le 2026-12-09 après revue de toutes les sessions locales (8 sessions, 8–9 déc. 2026). Complète le skill `tokenopt` (fusion 2026-12-14 de l'ancien skill `token-optimization`) ; chaque règle provient d'un blocage réel rencontré et corrigé en session.

- **Test décisif des blocages** : quand une action est bloquée, prouve que le blocage est réel par un test unique et décisif (une requête fraîche pour lire la vraie erreur) avant de construire un contournement. Aucun travail sur un faux blocage.
- **Générer et consommer par lots** : quand un travail produit des résultats intermédiaires à durée de vie courte (URLs signées, jetons temporaires), traite par petits lots et consomme chaque lot immédiatement après sa génération — ne jamais laisser expirer un travail déjà fait.
- **Reprise résiliente** : si une source échoue ou rate-limite en rafale, note la progression acquise, attends brièvement, puis reprends plus calmement — ne ré-émets jamais la même rafale d'appels.
- **Progression persistante, vérification unique** : pour tout travail en plusieurs passes, sauvegarde l'état après chaque passe (scratchpad ou fichier) et valide le résultat final par un contrôle global unique, pas par de nombreuses sondes.
- **Point d'étape à la demande** : sur demande explicite en cours de tâche, réponds par un résumé compact (fait / bloqué / prochaine étape), puis continue en silence jusqu'à la réponse finale.
