# Hooks ~/.vibe/hooks — état actuel (2026-12-14)

## Hooks actifs (déclarés dans ~/.vibe/hooks.toml)

## Fichiers

- `patterns.txt` — patterns de blocage, un regex par ligne (éditable).
- `reports/` — tests et analyses.
- `tools/` — logique Python des hooks.

## Notes

- Vibe appelle les `.sh` via bash ; chemin sans espace grâce au symlink
  `/mnt/c/vibe-hooks` → `~/.vibe/hooks`. Les `.sh`/`.py` doivent rester en LF
  (un `.sh` en CRLF refuse de s'exécuter sous bash).
- Fail open partout : payload invalide → exit 0 sans sortie.
- Une modification de `hooks.toml` ne prend effet qu'à la **nouvelle session**.
