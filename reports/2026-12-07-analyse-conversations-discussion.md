# Analyse des conversations — dossier `G:\Projet\Discussion` (2026-12-07)

Analyse automatique de **toutes les conversations Vibe** (journals de
`~/.vibe/logs/session/unified/*/journal/*.jsonl`, 72,6 Mo) via
[`tools/analyze-journals.js`](../tools/analyze-journals.js). Script rejouable :
`node tools/analyze-journals.js` → rapport JSON complet.

## Chiffres clés

| Métrique | Valeur |
|---|---|
| Sessions analysées | 34 (13 principales + 20 sous-agents + session courante) |
| Appels LLM | 562 |
| Messages utilisateur | 23 |
| Tokens totaux | **37,3 M** (input 36,8 M · cache 33,9 M · output 0,54 M · reasoning 0,22 M) |
| Taux de cache | **48,0 %** |
| Appels d'outils | 1 129 (`read_file` 435 = 38,5 % · `bash` 338 = 29,9 % · `edit` 153 · `write_file` 121 · autres 82) |
| Résultats d'outils versés dans le contexte | 1 148, soit **8,1 Mo** (moyenne 7,1 Ko) |
| Sorties tronquées (`was_truncated`) | 58, dont **4 > 80 Ko** (max **546 Ko** en un seul appel) |
| Commandes en échec (rc ≠ 0) | **84** |
| Contexte max d'une session | **280 k tokens** d'input (session de migration du pack de skills) |

## Diagnostic

Le coût ne vient **pas** des réponses (0,54 M d'output) mais du **contexte rejoué en
entrée** (36,8 M d'input, dont 48 % déjà en cache). Quatre postes de gaspillage :

1. **Grosses sorties versées dans le contexte.** Un listing récursif de `.work` a injecté
   546 Ko (~130 k tokens) d'un coup, tronqué ensuite ; 58 sorties tronquées au total.
   → *compute instead of read* : rediriger vers un fichier, compter/filtrer, ne garder
   que le résultat agrégé (plafond ~80 Ko par sortie).
2. **Commandes bash en échec (84).** Fautes de dialecte PowerShell (`ls -la`,
   `2>/dev/null`, `head`, `python` = stub WindowsApps, `List`) → chacune = 1 appel LLM
   complet + sortie d'erreur, pure perte.
   → check-list dialecte Windows : `Get-ChildItem`/`Select-Object`/`Select-String`,
   `node` pour les scripts, vérifier qu'un exécutable existe avant de l'appeler.
3. **Relectures et ré-exécutions.** Mêmes fichiers relus jusqu'à **6× entre sessions**
   (SKILL.md de pdf-viewer, commandes, etc.) ; appels API GitHub identiques répétés 3–4× ;
   même script `node` relancé 2× après troncature. `read_file` = 38,5 % de tous les appels.
   → lire avec `offset`/`limit` ou grep d'abord, ne pas relire ce qui est déjà en
   contexte, mettre en cache dans le scratchpad, centraliser les bilans dans
   `token-optimization.md` au lieu de les faire relire par N sessions.
4. **Rétrospectives multi-agents.** 9 sous-agents sollicités pour un « audit
   rétrospectif » du même projet (Blender RizomUV bridge) alors que le bilan était déjà
   centralisé. → 1 sous-agent par question ciblée ; le hook bloque désormais ces
   demandes (patterns dans `patterns.txt`, rechargés depuis ce dépôt).

## Voies d'optimisation retenues (intégrées au hook / à la mémoire)

- `patterns.txt` : nouveaux patterns de blocage issus de cette analyse (« analyse
  toutes les conversations », « rejoue l'historique », « relis tous les fichiers du
  dossier », « recalcule les stats de consommation », …), rechargés **automatiquement
  depuis ce dépôt GitHub** par le hook (cache 1 h).
- Hook `token-optimization.ps1` v2 : recharge des patterns distants depuis
  raw.githubusercontent.com (best effort, timeout 3 s, fallback cache local puis
  patterns embarqués) + `tools/sync-from-github.ps1` pour un rechargement complet du
  dépôt dans `~/.vibe/hooks/`.
- Règles ajoutées dans `token-optimization.md` : plafond de taille des sorties, dialecte
  PowerShell, pas de relecture/ré-exécution, délégation ciblée.

## Limites de l'analyse

- Les tokens « cached » sont comptés comme lus (facturation réelle selon l'API) ; le taux
  de 48 % montre que la moitié du contexte est re-facturée à chaque appel.
- Les sessions enfants héritent du contexte parent : leur input élevé reflète en partie
  le contexte transmis, pas seulement leur propre travail.
