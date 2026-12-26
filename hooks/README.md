# Hooks ~/.vibe/hooks — état actuel (2026-12-21)

## Hooks actifs (déclarés dans ~/.vibe/hooks.toml)

- **ConfigGuard** (`pre_agent`) — parse `~/.vibe/config.toml`, récupère le schéma officiel et le valide si `jsonschema` est disponible ; sinon la validation JSON Schema est explicitement documentée comme non exécutée.
- **SkillActivation** (`pre_agent`, ajouté 2026-12-15, étendu 2026-12-21) — détecte les déclencheurs dans le prompt (`caveman mode`, `poster`, `art algorithmique`, `charte graphique`, `design d'interface`, `fiches de paie`, `ARE`, `net imposable`, `case 1AP`, `déclaration de revenus`…) et injecte un **court pointeur** en `additional_context`. Le modèle charge le `SKILL.md` avec l'outil natif `skill`, avec repli `read_file` sur le chemin absolu si le catalogue ne le connaît pas. Activation demandée une seule fois par session (état dans `.state/<session_id>.json`) ; ce n'est pas une preuve que le modèle a effectivement chargé la skill, et il n'y a pas de réinjection après compaction. Désactivation : `stop caveman` / `mode normal`. Couvre `caveman-vibe`, `algorithmic-art-vibe`, `canvas-design-vibe`, `brand-guidelines-vibe`, `frontend-design-vibe` et `analyse-dossiers-fiscaux`.
- **SuperpowersActivation** (`pre_agent`) — injecte une seule fois par session un pointeur vers `using-superpowers-vibe` ; chargement via l'outil natif `skill`, avec repli `read_file` si nécessaire. Pas de réinjection après compaction (état dans `.state/superpowers_<session_id>.json`).

## Fichiers

- `tools/` — logique Python des hooks (`config_guard.py` pour ConfigGuard, `skill_activation.py` pour SkillActivation, `superpowers_activation.py` pour SuperpowersActivation).

## Notes

- Vibe appelle les `.sh` via bash ; chemin sans espace grâce au symlink
  `/mnt/c/vibe-hooks` → `~/.vibe/hooks`. Les `.sh`/`.py` doivent rester en LF
  (un `.sh` en CRLF refuse de s'exécuter sous bash).
- Fail open partout : payload invalide → exit 0 sans sortie.
- Une modification de `hooks.toml` ne prend effet qu'à la **nouvelle session**.

## Extension fiscale du 2026-12-21

- Le déclencheur `analyse-dossiers-fiscaux` vise les documents fiscaux explicites ou les signaux « calcul » + « impôt » dans la même phrase ; il ne s'active ni sur le seul mot « pas », ni sur « calculatrice » sans « impôt ». Validation : 11 prompts positifs, 4 négatifs et injection unique par session.
- La procédure et son cas fictif sont dans `~/.vibe/skills/analyse-dossiers-fiscaux/` ; les méthodes de recherche sont dans `~/.vibe/knowledge/recherche-documents-sensibles/KNOWLEDGE.md`.
- Tester le hook avec un payload `pre_agent` fictif via `bash ~/.vibe/hooks/skill-activation.sh`, puis vérifier qu'une session différente ne réutilise pas l'état du test. Ne jamais utiliser de document personnel dans ce test.

## Optimisation du contexte (2026-12-21)

- Les hooks d'activation n'injectent plus le corps des `SKILL.md` : ils demandent un chargement via l'outil natif `skill`, avec un repli `read_file` vers le chemin absolu si le catalogue de la session ne connaît pas la skill. Cela évite les doubles copies et rend la part « skills » visible dans le breakdown de contexte.
- Le pointeur reste court et persistant ; l'activation est demandée une seule fois par session. Ce marqueur ne prouve pas le chargement effectif : après une compaction ou un refus de l'outil, charger manuellement la skill avec l'outil natif ou `read_file`, ou ouvrir une nouvelle session. Une skill déjà chargée par l'outil natif peut répondre « already loaded » sans recopier son corps.
- Tests à rejouer après toute modification : compilation Python, `bash -n` des wrappers, payload fictif positif/négatif, second appel sans réinjection, et payload invalide sans sortie. Ne jamais utiliser de document personnel dans ces tests.
- La variante `hooks-windows-wsl.toml` est alignée sur les mêmes pointeurs. ConfigGuard cherche d'abord `vibe.exe`, puis le binaire `vibe` du PATH sous Linux/macOS ; la validation JSON Schema reste conditionnée à la présence du module `jsonschema`.
- La procédure et les mesures avant/après sont dans `~/.vibe/knowledge/context-economie/KNOWLEDGE.md`.
