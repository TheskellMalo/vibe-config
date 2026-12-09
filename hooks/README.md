# Token Optimization (hook Vibe)

Hook `pre_agent` pour **Mistral Vibe** qui bloque automatiquement, avant même que le
modèle ne les lise, les demandes redondantes et coûteuses en tokens (audit complet de
la conversation, interroger tous les sous-agents, Â« reprendre depuis le dÃ©but Â», etc.).
Le message est stoppÃ© avec une raison affichÃ©e.

## Contenu

| Fichier | RÃ´le |
|---|---|
| `token-optimization.ps1` | Script du hook (lit le prompt en JSON sur stdin, matche des patterns, rÃ©pond `decision: deny`) |
| `token-optimization.md` | MÃ©moire : ce qui a marchÃ©, quoi Ã©viter, cas de redondance relevÃ©s |
| `README.md` | Ce fichier |

## Installation (Windows)

1. Copier `token-optimization.ps1` dans `%USERPROFILE%\.vibe\hooks\`
2. CrÃ©er/Ã©diter `%USERPROFILE%\.vibe\hooks.toml` :

```toml
[[hooks]]
name = "Token Optimization"
type = "pre_agent"
command = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.vibe\hooks\token-optimization.ps1"'
timeout = 10.0
```

3. `/reload` ou redÃ©marrer Vibe.

## Ce que Ã§a bloque (avec la raison affichÃ©e)

- Â« audit complet Â», Â« audit de tout ce que tu as fait Â», Â« audit rÃ©trospectif Â»
- Â« reprendre la conversation depuis le dÃ©but Â»
- Â« interroge tous les sous-agents / parle Ã  tous les agents Â»
- Â« liste-moi toutes tes actions Â», Â« recentralise tout Â»
- Â« combien de tokens Ã§a coÃ»te Â», Â« Ã©conomiser des tokens Â» (en demande d'action)
- Â« enregistre dans ta mÃ©moire Â» (en masse), Â« refais un audit Â»

## Ce qui passe toujours

- Les demandes normales et ciblÃ©es.
- La maintenance du hook lui-même (le mot Â« hook Â» laisse passer, pour pouvoir le
  modifier/dÃ©sactiver).

## DÃ©sactiver

Supprimer le bloc `[[hooks]]` de `hooks.toml`, ou renommer le `.ps1`.

## Pourquoi

Éviter de rejouer des boucles déjà faites (ex. : 3 vagues d'audits convergentes,
interroger 9 sous-agents pour un bilan déjà centralisÃ©) qui ne produisent aucune
information nouvelle et consomment beaucoup de tokens. Voir `token-optimization.md`.

## Installation (Linux/macOS)

1. Copier `token-optimization.sh`, `sync-from-github.sh`, `patterns.txt` et
   `token-optimization.md` dans `~/.vibe/hooks/` puis `chmod +x ~/.vibe/hooks/*.sh`
   (automatique via `scripts/import-vibe-config.sh` du depot vibe-config).
2. `~/.vibe/hooks.toml` (variante Linux, cf. `hooks-linux.toml` du depot) :

```toml
[[hooks]]
name = "Token Optimization"
type = "pre_agent"
command = 'bash "$HOME/.vibe/hooks/token-optimization.sh"'
timeout = 15.0
```

3. `/reload` ou redemarrer Vibe. Recharger les patterns :
   `bash ~/.vibe/hooks/sync-from-github.sh`.
