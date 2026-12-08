# Token Optimization (hook Vibe)

Hook `pre_agent` pour **Mistral Vibe** qui bloque automatiquement, avant mÃªme que le
modÃ¨le ne les lise, les demandes redondantes et coÃ»teuses en tokens (audit complet de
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
- La maintenance du hook lui-mÃªme (le mot Â« hook Â» laisse passer, pour pouvoir le
  modifier/dÃ©sactiver).

## DÃ©sactiver

Supprimer le bloc `[[hooks]]` de `hooks.toml`, ou renommer le `.ps1`.

## Pourquoi

Ã‰viter de rejouer des boucles dÃ©jÃ  faites (ex. : 3 vagues d'audits convergentes,
interroger 9 sous-agents pour un bilan dÃ©jÃ  centralisÃ©) qui ne produisent aucune
information nouvelle et consomment beaucoup de tokens. Voir `token-optimization.md`.
