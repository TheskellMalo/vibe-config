# TokenOPT — tests avant/après (2026-12-14)

Portage Vibe du dépôt JuliusBrussee/caveman sous le nom **TokenOPT**.
Lancement : `bash -c 'python3 /mnt/c/Users/Arnaud*/.vibe/hooks/tools/test_tokenopt.py'`

## Tests unitaires — 31/31 OK (ALL_OK)

(23 tests initiaux + 8 tests de régression ajoutés après la première revue :
queue conservée pour 31–45 lignes, pas de compression si n ≤ 30 lignes, détection
chemin `C:\...`, `RE_OFF` élargi : « désactive/arrête le mode/stoppe tokenopt ».)

## Revue multi-modèles (2026-12-14)

- **Passe 1** — 3 auditeurs indépendants (GLM 5.3, DeepSeek V4.1 Flash,
  Mistral Large 4, aucun = modèle auteur) : 2 failles hautes + moyennes repérées
  (trim pouvant allonger la sortie, trim sans `match` sur `read_file`, erreurs
  tardives perdues, JSON valide tronqué, regex de mode à faux positifs, flag non
  atomique, bypass `tokenopt` manquant dans Token Optimization). **Toutes corrigées.**
- **Passe 2** — re-audit avec un 4e modèle (GLM 5.3 Flash) après corrections :
  **ALL_OK** (8/8 corrections présentes, contrat vérifié, tests 38/38 OK, hooks
  actifs en live dans la session d'audit : injection voix + trim visibles).
- Tests après corrections : **38/38 OK — ALL_OK**, flag `.tokenopt-mode` sauvegardé
  et restauré par la suite de tests.

- pre_agent `TokenOPT Voice` : injection du contexte par défaut (mode full, 1545 cars),
  mode ultra (763 cars), `stop tokenopt` → off persistant, réactivation `caveman` → full,
  payload invalide → fail open (exit 0, rien).
- post_tool `TokenOPT Trim` : texte court/absent/invalide → pass through ; texte de
  768 952 cars → 1 872 cars (`decision=deny`, marqueur `[tokenopt-trim]`, ligne
  d'erreur + `returncode: 1` conservés) ; ligne unique de 600 000 cars → 4 113 cars.
- `hooks.toml` : TOML valide (tomllib), 3 hooks (`Token Optimization`, `TokenOPT Voice`
  pre_agent, `TokenOPT Trim` post_tool), chaque commande pointe vers un fichier existant.

## Mesure avant/après (vraies sorties d'outils des journals `~/.vibe/logs`)

- 1re passe (6 fichiers jsonl, 966 sorties > 500 cars) : 4 256 519 → 2 433 225 cars,
  **-42,8 %** (201/966 compressées).
- dernière passe (10 fichiers, 1 811 sorties) : 6 234 983+ → 4 282 998 cars,
  **-32,4 %** (303/1 811 compressées) — le % varie avec le mix de sorties courtes.
- plus grosse sortie : 89 147 → 10 236 cars

(Pour mémoire, caveman annonce 42,9 % sur ses sessions « read less » — ordre de
grandeur identique. Le coût d'input du contexte voix injecté à chaque tour est
~1 545 cars en full, ~763 en ultra, récupéré dès la première grosse sortie.)

## Mise à jour 2026-12-14 (fusions)

- Le skill `token-optimization` a fusionné dans `skills/tokenopt/SKILL.md` (voix + méthode).
- Les 2 hooks `pre_agent` (`Token Optimization` + `TokenOPT Voice`) ont fusionné en un
  seul hook `TokenOPT` (`tools/tokenopt.py` : blocage + voix) ; `hooks.toml` = 2 hooks ;
  `token-optimization.sh`, `tokenopt-voice.sh` et les 3 `.ps1` orphelins supprimés ;
  mémoire et README de l'ancien hook archivés dans `reports/archives-token-optimization/`.
- Dernière passe après fusions : **41/41 tests OK** (dont 4 nouveaux : blocage `deny`
  sur patterns, non-touché du flag par le blocage, bypass maintenance), -25,3 %
  sur 3 912 sorties (30 fichiers).
