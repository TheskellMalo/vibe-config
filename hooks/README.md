# Token Optimization (hook Vibe)

Hook `pre_agent` pour **Mistral Vibe** qui bloque automatiquement, avant même que le
modèle ne les lise, les demandes redondantes et coûteuses en tokens (audit complet de
la conversation, interroger tous les sous-agents, « reprendre depuis le début », etc.).
Le message est stoppé avec une raison affichée.

## Contenu

| Fichier | Rôle |
|---|---|
| `token-optimization.ps1` | Script du hook (lit le prompt en JSON sur stdin, matche des patterns, répond `decision: deny`) |
| `patterns.txt` | Patterns de blocage, un regex par ligne (source unique, éditable) |
| `token-optimization.md` | Mémoire : ce qui a marché, quoi éviter, cas de redondance relevés |
| `README.md` | Ce fichier |

## Installation (Windows)

1. Copier `token-optimization.ps1` dans `%USERPROFILE%\.vibe\hooks\`
2. Créer/éditer `%USERPROFILE%\.vibe\hooks.toml` :

```toml
[[hooks]]
name = "Token Optimization"
type = "pre_agent"
command = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.vibe\hooks\token-optimization.ps1"'
timeout = 10.0
```

3. `/reload` ou redémarrer Vibe.

## Ce que ça bloque (avec la raison affichée)

- « audit complet », « audit de tout ce que tu as fait », « audit rétrospectif »
- « reprendre la conversation depuis le début »
- « interroge tous les sous-agents / parle à tous les agents »
- « liste-moi toutes tes actions », « recentralise tout »
- « combien de tokens ça coûte », « économiser des tokens » (en demande d'action)
- « enregistre dans ta mémoire » (en masse), « refais un audit »

## Ce qui passe toujours

- Les demandes normales et ciblées.
- La maintenance du hook lui-même (le mot « hook » laisse passer, pour pouvoir le
  modifier/désactiver).

## Désactiver

Supprimer le bloc `[[hooks]]` de `hooks.toml`, ou renommer le `.ps1`.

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

3. `/reload` ou redemarrer Vibe.

Les patterns vivent dans `patterns.txt` (source unique : `hooks/patterns.txt` du dépôt
`vibe-config`, déployé par `scripts/import-vibe-config.*`). L'ancien dépôt séparé
`vibe-token-optimization` a été fusionné ici le 2026-12-09.

## Installation (Windows + WSL)

Sur un poste Windows où l'outil bash de Vibe passe par **WSL** (Git Bash non installé),
le harness exécute les commandes de hooks via `/bin/bash`, pas via PowerShell :

- `powershell ...` échoue alors à chaque tour avec `/bin/bash: line 1: powershell: command not found` (warning affiché, hook inactif) ;
- un chemin contenant un **espace** (`/mnt/c/Users/<nom avec espace>/...`) casse sous `cmd.exe` → exit 127 ;
- les hooks sont lus au démarrage : après toute modif de `hooks.toml`, faire `/reload` ou redémarrer Vibe.

`scripts/import-vibe-config.ps1` détecte WSL, crée le symlink sans espace
`/mnt/c/vibe-hooks -> %USERPROFILE%\.vibe\hooks` et déploie `hooks-windows-wsl.toml` :

```toml
[[hooks]]
name = "Token Optimization"
type = "pre_agent"
command = 'bash /mnt/c/vibe-hooks/token-optimization.sh'
timeout = 15.0
```

Sans WSL, la variante PowerShell (`hooks.toml`) reste correcte.
Pour un processus Vibe déjà lancé avec l'ancienne commande : shim `powershell` dans
`~/.local/bin` (WSL) qui traduit `-File C:\...\x.ps1` en `bash /mnt/.../x.sh`.
