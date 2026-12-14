# Token Optimization (hook Vibe)

Hook `pre_agent` pour **Mistral Vibe** qui bloque automatiquement, avant même que le
modèle ne les lise, les demandes redondantes et coûteuses en tokens (audit complet de
la conversation, interroger tous les sous-agents, « reprendre depuis le début », etc.).
Le message est stoppé avec une raison affichée.

## Contenu

| Fichier | Rôle |
|---|---|
| `token-optimization.sh` | Script du hook (bash : lit le prompt en JSON sur stdin, matche des patterns, répond `decision: deny`) |
| `patterns.txt` | Patterns de blocage, un regex par ligne (source unique, éditable) |
| `token-optimization.md` | Mémoire : ce qui a marché, quoi éviter, cas de redondance relevés |
| `README.md` | Ce fichier |

## Installation (Windows, réelle sur ce poste)

Vibe exécute les hooks via bash (WSL) ; le chemin sans espace passe par un symlink.

1. Créer le symlink : `ln -s ~/.vibe/hooks /mnt/c/vibe-hooks` (depuis WSL).
2. `~/.vibe/hooks.toml` :

```toml
[[hooks]]
name = "Token Optimization"
type = "pre_agent"
command = 'bash /mnt/c/vibe-hooks/token-optimization.sh'
timeout = 15.0
```

3. Nouvelle session (les hooks de `hooks.toml` ne se rechargent pas au `/reload`).

## Ce que ça bloque (avec la raison affichée)

- « audit complet », « audit de tout ce que tu as fait », « audit rétrospectif »
- « reprendre la conversation depuis le début »
- « interroge tous les sous-agents / parle à tous les agents »
- « liste-moi toutes tes actions », « recentralise tout »
- « combien de tokens ça coûte », « économiser des tokens » (en demande d'action)
- « enregistre dans ta mémoire » (en masse), « refais un audit »

## Ce qui passe toujours

- Les demandes normales et ciblées.
- La maintenance du hook lui-même (les mots « hook », « tokenopt », « désactiv »
  laissent passer, pour pouvoir le modifier/désactiver).

## Désactiver

Supprimer le bloc `[[hooks]]` de `hooks.toml`, ou renommer le `.sh`.

## Pourquoi

Éviter de rejouer des boucles déjà faites (ex. : 3 vagues d'audits convergentes,
interroger 9 sous-agents pour un bilan déjà centralisé) qui ne produisent aucune
information nouvelle et consomment beaucoup de tokens. Voir `token-optimization.md`.

## Installation (Linux/macOS)

1. Copier `token-optimization.sh`, `patterns.txt` et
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

3. Nouvelle session.

Les patterns vivent dans `patterns.txt` (source unique : `hooks/patterns.txt` du dépôt
`vibe-config`, déployé par `scripts/import-vibe-config.*`). L'ancien dépôt séparé
`vibe-token-optimization` a été fusionné ici le 2026-12-09.
