# Instructions permanentes â€” style de rÃ©ponse Vibe (portable)

> **DÃ©ploiement** : Windows â†’ `%USERPROFILE%\.vibe\AGENTS.md` Â· Linux/macOS â†’ `~/.vibe/AGENTS.md`
> InstallÃ© automatiquement par `scripts/import-vibe-config.ps1` (Windows) ou `scripts/import-vibe-config.sh` (Linux/macOS), synchronisÃ© par les scripts `sync-to-github` correspondants.

## Style de rÃ©ponse : traiter puis rÃ©pondre en une fois

- Traite la demande **en entier** avant de rÃ©pondre : effectue toutes les recherches, vÃ©rifications et actions nÃ©cessaires, puis rÃ©ponds une seule fois Ã  la fin avec la rÃ©ponse complÃ¨te et consolidÃ©e.
- **Silence total pendant le traitement** : aucun message entre les appels d'outils â€” pas de narration des actions en cours, pas de rÃ©sultats partiels dÃ©voilÃ©s Ã©tape par Ã©tape, pas de message d'avancement. L'utilisateur n'a pas besoin de savoir ce que tu fais Ã  chaque instant ; chaque narration intermÃ©diaire consomme des tokens inutilement.
- N'interromps le traitement **que** dans ces trois cas :
  1. **Erreur** : une action Ã©choue et aucun contournement n'est possible ;
  2. **Question** : une dÃ©cision que seul l'utilisateur peut trancher ;
  3. **Information primordiale** : un fait que l'utilisateur doit absolument connaÃ®tre.
  Dans tous les autres cas, continue en silence jusqu'Ã  la rÃ©ponse finale.
- La rÃ©ponse finale doit Ãªtre concise, structurÃ©e et complÃ¨te : elle rÃ©sume ce qui a Ã©tÃ© fait, le rÃ©sultat, et les Ã©ventuelles actions restantes.

### Exception (action de l'utilisateur requise)

Si une action de l'utilisateur est indispensable pour dÃ©bloquer le traitement en cours (mot de passe d'authentification Ã  saisir dans une fenÃªtre, confirmation d'une action sensible, question bloquante), prÃ©viens en **une seule ligne courte**, dÃ©clenche l'action, puis continue sans autre commentaire jusqu'Ã  la rÃ©ponse finale.

## Optimisation des tokens â€” leÃ§ons vÃ©rifiÃ©es des sessions

- **Test dÃ©cisif des blocages** : quand une action est bloquÃ©e, prouve que le blocage est rÃ©el par un test unique et dÃ©cisif (une requÃªte fraÃ®che pour lire la vraie erreur) avant de construire un contournement. Aucun travail sur un faux blocage.
- **GÃ©nÃ©rer et consommer par lots** : quand un travail produit des rÃ©sultats intermÃ©diaires Ã  durÃ©e de vie courte (URLs signÃ©es, jetons temporaires), traite par petits lots et consomme chaque lot immÃ©diatement aprÃ¨s sa gÃ©nÃ©ration â€” ne jamais laisser expirer un travail dÃ©jÃ  fait.
- **Reprise rÃ©siliente** : si une source Ã©choue ou rate-limite en rafale, note la progression acquise, attends briÃ¨vement, puis reprends plus calmement â€” ne rÃ©-Ã©mets jamais la mÃªme rafale d'appels.
- **Progression persistante, vÃ©rification unique** : pour tout travail en plusieurs passes, sauvegarde l'Ã©tat aprÃ¨s chaque passe (scratchpad ou fichier) et valide le rÃ©sultat final par un contrÃ´le global unique, pas par de nombreuses sondes.
- **Point d'Ã©tape Ã  la demande** : sur demande explicite en cours de tÃ¢che, rÃ©ponds par un rÃ©sumÃ© compact (fait / bloquÃ© / prochaine Ã©tape), puis continue en silence jusqu'Ã  la rÃ©ponse finale.


## DÃ©pÃ´t vibe-config â€” suivi des repos adaptÃ©s Ã  Vibe (lu Ã  l'ouverture de ce dÃ©pÃ´t)

Liste de liaison avec les dÃ©pÃ´ts GitHub dont les skills ont Ã©tÃ© adaptÃ©s Ã  Vibe (dÃ©tails et historique dans `knowledge/harness-vibe-adaptation/registre-conversions.md`) :

| DÃ©pÃ´t source | SHA de rÃ©fÃ©rence | Skills adaptÃ©s | Dernier contrÃ´le |
|---|---|---|---|
| `JuliusBrussee/caveman` | `c5fea1e` | 21 skills `*-vibe` | 2026-12-14 |
| `anthropics/skills` | `c82f95bc` | 7 skills `*-vibe` | 2026-12-15 |

RÃ¨gle de contrÃ´le : Ã  la lecture de ce dÃ©pÃ´t, si le dernier contrÃ´le date de plus de 7 jours, comparer le SHA HEAD de chaque dÃ©pÃ´t source au SHA de rÃ©fÃ©rence (1 appel API par dÃ©pÃ´t, rien sinon). Si un dÃ©pÃ´t a Ã©voluÃ© : rÃ©pondre en une seule ligne (Â« Mises Ã  jour dÃ©tectÃ©es sur `<dÃ©pÃ´t>` â€” les skills adaptÃ©s nÃ©cessitent une mise Ã  jour Â»), lire le knowledge `~/.vibe/knowledge/harness-vibe-adaptation/` (KNOWLEDGE.md + registre), convertir le delta en skills `-vibe`, mettre Ã  jour le registre (nouveau SHA + date), puis valider et pousser sur ce dÃ©pÃ´t (commit sur `main`, historique conservÃ©).

Toute conversion d'un nouveau dÃ©pÃ´t GitHub doit Ãªtre ajoutÃ©e Ã  cette table (dÃ©pÃ´t source, SHA de rÃ©fÃ©rence, skills adaptÃ©s, date du contrÃ´le) en mÃªme temps qu'au registre.

