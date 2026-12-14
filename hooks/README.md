# Hooks ~/.vibe/hooks — état actuel (2026-12-14)

## Hooks actifs (déclarés dans ~/.vibe/hooks.toml)

| Hook | Fichier | Type | Rôle |
|---|---|---|---|
| `TokenOPT` | `tokenopt.sh` → `tools/tokenopt.py` (+ `tools/tokenopt_voice.py` : mode/contextes) | `pre_agent` | **Unifié** (fusion des anciens `Token Optimization` + `TokenOPT Voice`) : 1) bloque les demandes redondantes coûteuses en tokens (`patterns.txt` + fallback embarqué, bypass maintenance : hook/désactiv/tokenopt) ; 2) sinon injecte les règles de voix selon le mode (`.tokenopt-mode` : full/ultra/off) |
| `TokenOPT Trim` | `tokenopt-trim.sh` → `tools/tokenopt_trim.py` + `tokenopt_trim_lib.py` | `post_tool` (match : bash/process/run_typescript) | Compresse `tool_output_text` > 4000 cars (`decision=deny`). Jamais : JSON valide tronqué, sortie plus longue que l'entrée |
| `ConfigGuard` | `config-guard.sh` → `tools/config_guard.py` | `pre_agent` | Garde-fou (ajouté 2026-12-14) : valide `config.toml` contre le schéma officiel + TOML/JSON + règles d'adaptation (CRLF, frontmatter SKILL.md, py_compile). Invalide → avertissement injecté. Fail open |

## Fichiers

- `.tokenopt-mode` — flag du mode voix (`full` par défaut, `ultra`, `off`).
- `patterns.txt` — patterns de blocage, un regex par ligne (éditable).
- `tokenopt.md` — mémoire TokenOPT.
- `reports/` — tests, analyse, et `archives-token-optimization/` (mémoire + README de l'ancien hook de blocage, fusionné le 2026-12-14).
- `tools/` — logique Python des hooks + `test_tokenopt.py` (suite complète : 45 tests).

## Notes

- Vibe appelle les `.sh` via bash ; chemin sans espace grâce au symlink
  `/mnt/c/vibe-hooks` → `~/.vibe/hooks`. Les `.sh`/`.py` doivent rester en LF
  (un `.sh` en CRLF refuse de s'exécuter sous bash).
- Fail open partout : payload invalide → exit 0 sans sortie.
- Une modification de `hooks.toml` ne prend effet qu'à la **nouvelle session**.
