# Checklist — adapter un skill à Vibe (harness + environnement local)

Appliquer cette checklist après toute adaptation/import de skill ou de hook.
Lancer ensuite : `bash ~/.vibe/scripts/validate-vibe-config.sh --tests`
(sur Windows+WSL aussi : `bash /mnt/c/vibe-scripts/validate-vibe-config.sh --tests`)
(ConfigGuard, hook pre_agent, vérifie la même chose à chaque tour et avertit si KO.)

## Config

- `~/.vibe/config.toml` doit valider contre le schéma officiel : `vibe config schema`.
  Piège connu : `models` est un OBJET (`[models."alias"]` avec `name`, `provider`,
  `alias`), pas un tableau `[[models]]` (format Claude/legacy -> invalide en 3.2.3).
- Ne jamais importer de clés inconnues d'un autre harness (ex. `default_approval_policy = "auto-approve"`
  venu d'un dépôt externe : risque de sécurité, à bannir sauf choix explicite).
- Après import : lancer le validateur ; en cas d'échec restaurer les `*.pre-import.bak`
  (le script `scripts/import-vibe-config.ps1` durci le fait automatiquement).

## Hooks

- Les hooks lisent le payload stdin en JSON. Le VRAI payload pre_agent de Vibe contient
  `user_content` (liste de blocs `{"text": ...}`), PAS `prompt`. Lire les deux :
  `prompt = data.get("prompt") or ""` puis fallback sur `user_content`.
  Toujours tester avec un payload réaliste (user_content), pas seulement `{"prompt": ...}`.
- Fichiers `.sh` en LF uniquement (CRLF = `syntax error` sous bash). Ne jamais éditer
  un `.sh` avec un outil qui écrit du CRLF sans re-convertir (`sed -i 's/\r$//'`).
- Chemin des hooks sans espace pour cmd.exe : symlink `/mnt/c/vibe-hooks` -> `~/.vibe/hooks`,
  commande de la forme `bash /mnt/c/vibe-hooks/xxx.sh`.
- Tout hook doit fail-open : payload invalide ou erreur interne -> exit 0 sans sortie.
- Toute modification de `hooks.toml` ne prend effet qu'à la prochaine session (penser à
  recharger l'interface pour vérifier).
- `hooks/tools/*.py` doit passer `py_compile`.

## Skills

- `skills/<nom>/SKILL.md` : frontmatter `---` obligatoire avec `name:` et `description:`.
- Les règles spécifiques à un autre harness (Claude, etc.) doivent être traduites :
  chemins, noms d'outils, formats de payload, commandes.

## Vérification finale

- `bash ~/.vibe/scripts/validate-vibe-config.sh --tests` -> `VALIDATION GLOBALE: OK`.
- Suite hooks : `python3 ~/.vibe/hooks/tools/test_tokenopt.py` -> ALL_OK.
- Recharger l'interface (Desktop/CLI) puis confirmer dans le journal de la nouvelle
  session que les `hook_bindings` attendus sont enregistrés.
