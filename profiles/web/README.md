# Profil `web` — racine du dépôt

La **racine du dépôt vibe-config fait office de profil `web`** : c'est ce que lit la
synchronisation compte côté serveur Mistral (Vibe Work / Vibe web), en lecture seule.

Contenu attendu à la racine pour ce profil : `AGENTS.md`, `config.toml` (+ variante
`config-linux.toml`), `skills/`, `knowledge/`, `skills-registry-cache/`, `scripts/`,
`.github/`, `manifest.toml`.

Règle : **ne rien déplacer de la racine** sans vérifier que la synchro serveur le lit
encore — un déplacement casserait Vibe Work/web. Les éléments spécifiques à une
surface locale (Desktop, CLI) vont dans `profiles/desktop/` et `profiles/cli/` et
portent `profile = "desktop"` / `"cli"` dans `manifest.toml`.

Rien à importer en local pour ce profil : `web` n'est jamais sélectionné par les
scripts d'import (ils refusent `--profile web`).
