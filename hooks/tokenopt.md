# TokenOPT : mémoire

Adaptation Vibe du dépôt **JuliusBrussee/caveman** (analyse du 2026-12-14, clone dans
le scratchpad). Caveman coupe les tokens de deux façons : « say less » (voix caveman)
et « read less » (trim-2, compression de ce que l'agent lit). Voici le portage.

## Composants actifs

| Composant | Fichier | Hook | Rôle |
|---|---|---|---|
| Blocage + Voix (unifié) | `hooks/tokenopt.sh` → `tools/tokenopt.py` (+ `tools/tokenopt_voice.py` : mode/contextes) | `TokenOPT` (pre_agent) | 1) bloque les demandes redondantes coûteuses (`patterns.txt` + fallback embarqué, bypass maintenance : hook/désactiv/tokenopt) ; 2) sinon injecte les règles de voix selon le mode (`hooks/.tokenopt-mode` : `full` défaut, `ultra`, `off`) |
| Trim (read less) | `hooks/tokenopt-trim.sh` → `tools/tokenopt_trim.py` + `tokenopt_trim_lib.py` | `TokenOPT Trim` (post_tool, `match` = bash/process/run_typescript uniquement) | Compresse `tool_output_text` > 4000 caractères (tête 30 + lignes décisives 40+40 : erreurs/warnings/rc!=0/chemins + queue 15, lignes cap à 4000) via `decision=deny`. Never : JSON valide jamais tronqué, sortie jamais plus longue que l'entrée |
| Skill | `skills/tokenopt/SKILL.md` | — (user-invocable `/tokenopt`) | Voix + méthode d'optimisation du contexte (fusion du skill `token-optimization`, 2026-12-14 : lecture ciblée, batch, délégation, scratchpad) |

## Commandes dans le prompt

- `tokenopt` / `caveman` / `/caveman` → mode `full`
- `ultra` / `ultracave` / `megacave` → mode `ultra`
- `stop tokenopt` / `stop caveman` / `mode normal` → mode `off`

## Contrat technique (hérité de vibe:vibe)

- pre_agent : stdin = payload JSON ; sortie = `{"decision":"deny","reason":...}`
  (blocage d'une demande redondante) OU `{"hook_specific_output":{"additional_context":...}}`
  (règles de voix) OU rien.
- post_tool : `decision=deny` remplace `tool_output_text` par `reason` ; pipeline continue.
- Les hooks TokenOPT fail open (exit 0 sans sortie sur payload vide/invalide) : jamais de blocage.
- Sur ce poste, Vibe spawn les hooks via cmd.exe → chemins sans espace via le symlink
  `/mnt/c/vibe-hooks` (voir commentaire en tête de `hooks.toml`).
- `hooks.toml` n'appelle que les `.sh` (bash/WSL), qui doivent rester en LF.

## Historique

- 2026-12-14 : portage de caveman sous le nom **TokenOPT**. L'ancien hook
  `Concise Responses` (règle TheSkell seule) est remplacé par `TokenOPT Voice`
  (même règle TheSkell, version complète caveman) ; son archive
  `concise-responses.md` supprimée le même jour.
- 2026-12-14 : le skill `token-optimization` (méthode d'optimisation du contexte)
  fusionne dans `skills/tokenopt/SKILL.md` ; retrait des `.ps1` orphelins
  (`tokenopt-voice.ps1`, `tokenopt-trim.ps1`, `token-optimization.ps1`), jamais
  appelés par `hooks.toml`.
- 2026-12-14 : fusion des 2 hooks pre_agent (`Token Optimization` + `TokenOPT Voice`)
  en un seul hook `TokenOPT` (`tools/tokenopt.py`) — un processus de moins par tour.
  `token-optimization.sh` et `tokenopt-voice.sh` supprimés ; la mémoire et le README
  de l'ancien hook de blocage sont archivés dans `reports/archives-token-optimization/`.
  `patterns.txt` reste le fichier de patterns (source unique, éditable).
- Résultats des tests avant/après : `reports/2026-12-14-tokenopt-tests.md`.
