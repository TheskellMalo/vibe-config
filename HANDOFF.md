# HANDOFF — vibe-config : réflexion avant import, état canonique, historique

> Compilé le 2026-12-09 à partir du handoff initial « Erreur config Vibe Code (`user-toml` : Invalid statement) » et de l'intégralité de la session du 2026-12-09 (réparation encodage, durcissement du dépôt, réorganisation des hooks, analyse anti-pollution).
> **Tout agent (IA ou humain) qui touche à `~/.vibe` ou à ce dépôt lit ce document en premier.**
> Il complète sans remplacer : `README.md` (procédure IA en 7 étapes), `IMPORT.md` (mécanique d'import/sync), `scripts/verify-import.ps1` / `.sh` (contrôles d'encodage automatisés).

## 1. Ce que ce dépôt est — et n'est pas

- **Source unique de vérité** de la config Vibe portable (TheSkell) : `AGENTS.md`, `config.toml` (+ `config-linux.toml`), `hooks.toml` (+ `hooks-linux.toml`), `trusted_folders.toml`, `ui_startup_config.json`, `hooks/` (fichiers top-level uniquement), `skills/`, `skills-registry-cache/store/`, `scripts/`.
- **`manifest.toml`** (racine) : source unique de vérité **des fichiers gérés** — mappings repo↔déployé par OS, drapeaux verify (`ph_pre`/`ph_post`/`moj`/`tpl`), répertoires binaires. Lu par les 6 scripts via des parseurs embarqués (PS 5.1 / bash 3.2, sans dépendance, tolérants CRLF/BOM en lecture) ; **aucun fallback** : manifeste absent ou invalide = erreur fatale (re-pull). Jamais déployé dans `~/.vibe` (le verify `Post` le lit depuis le clone ou via `-Manifest`).
- **`.github/workflows/ci.yml`** : CI GitHub Actions (push/PR) qui refuse BOM, mojibake, TOML invalide ou régression de scripts : tomllib (manifeste + cohérence manifeste↔dépôt + TOML racine), `verify-import` Pre sur les 2 OS, ShellCheck, PSScriptAnalyzer (+ syntaxe PS 5.1), import end-to-end réel sous Windows PowerShell 5.1 sur runner Windows.
- `reports/` et `tools/` (racine) : artefacts d'analyse des conversations (2026-12-07) — documentation, **jamais déployés** par l'import.
- L'ancien dépôt séparé `vibe-token-optimization` a été **fusionné ici le 2026-12-09, puis supprimé** (il renvoie 404). Ne jamais le ressusciter, ni réimporter une de ses copies locales héritées (voir §6.4).

## 2. Méthode de réflexion avant application (protocole obligatoire)

L'import n'est **jamais** un simple copier-coller. Le clonage de la configuration ne s'applique qu'après réflexion, dans cet ordre :

### Phase 1 — Identifier l'environnement
- OS : Windows (PowerShell) → `scripts/import-vibe-config.ps1` + `config.toml` + `hooks.toml` ; Linux/macOS (bash) → `scripts/import-vibe-config.sh` + `config-linux.toml` + `hooks-linux.toml`.
- git absent ? Le clonage reste possible via l'API GitHub / connecteur `connector_github_app` (dépôt privé : pas de fetch anonyme — un raw fetch anonyme renvoie 404).

### Phase 2 — Auditer la config EN COURS (`~/.vibe`)
- `scripts/verify-import.* -Mode Post` : 10 contrôles (BOM, UTF-8 strict, placeholders résiduels, mojibake cp1252).
- Santé du harness : `~/.vibe/logs/vibe.log` sans `Invalid statement` ni `Ignoring the trust store` — si présents → encodage cassé (cf. §5), réparer d'abord.
- Hooks liés et exécutés (journal de session : entrées `hook_run_started/completed`).
- **Version** : comparer chaque fichier local aux SHA canoniques (§3), via la méthode du §4 (jamais en brut).

### Phase 3 — Décider (réflexion versionnelle, sans régression)
- Config locale **saine et à jour** → **ne rien importer**.
- Config locale saine mais en retard → import **sélectif** des seuls fichiers divergents.
- Config locale **cassée** (BOM/mojibake) → réparer depuis ce dépôt (la source propre), jamais l'inverse.
- **Jamais** de fusion depuis une copie tierce ou héritée : les vieilles copies ont déjà pollué le harness une fois (§6.4–6.5).

### Phase 4 — Intégrer sans casser
- Passer par les scripts d'import de l'OS : lecture `-Encoding UTF8`, écriture `[IO.File]::WriteAllText(..., UTF8Encoding($false))`, backups automatiques `*.pre-import.bak`.
- `scripts/verify-import.* -Mode Pre` sur le clone du dépôt **avant** : tout `FAIL` interdit l'import.
- Ne jamais écraser un fichier local sain par une version non vérifiée.

### Phase 5 — Vérifier après
- `verify-import -Mode Post` → exit 0 obligatoire (10/10 OK).
- `vibe.log` propre (aucun `Invalid statement` / `Ignoring the trust store` après le redémarrage).
- Smoke test du hook Token Optimization : deny avec raison sur un pattern redondant, passage d'un prompt normal et de la maintenance (mot « hook »).

### Phase 6 — Hygiène anti-pollution
- Après import **validé** : supprimer les backups (`*.pre-import.bak`, `*.pre-fix-enc.bak`, etc.) — politique TheSkell (ils s'étaient accumulés : 9 fichiers / 33,8 Ko dans `hooks/`).
- Aucune copie locale parallèle d'anciennes versions ; un seul dossier de référence du dépôt ; rien d'autre dans `~/.vibe/hooks` que les fichiers déployés + `reports/` + `tools/`.

### Phase 7 — Interdits absolus
- **Ne jamais pousser les fichiers déployés vers ce dépôt.** Le dépôt tient les **sources portables** (placeholders `__USERPROFILE*`, fins de ligne normalisées par `.gitattributes`) ; le local tient le **déployé** (chemins résolus, fins de ligne OS). Pousser le déployé casse la portabilité (divergences mesurées : +16 octets sur `token-optimization.ps1`, +4 sur `.sh`, cf. §4).
- Ne jamais réintroduire de BOM (§5), ni de copie d'ancien dépôt (§6.4).

## 3. État canonique (SHA de blobs GitHub, branche `main`, relevé 2026-12-09, actualisé le soir même — manifeste, CI, scripts durcis)

| Fichier | SHA (12 premiers) | Octets | Déployé par l'import |
|---|---|---|---|
| `AGENTS.md` | `554c6facfcf5` | 3382 | oui |
| `config.toml` | `d09fb17c8363` | 19931 | oui (Windows) |
| `config-linux.toml` | `69c0f9464d65` | 894 | oui (Linux/macOS) |
| `hooks.toml` | `14eea220d16f` | 619 | oui (Windows) |
| `hooks-linux.toml` | `b097e498521a` | 697 | oui (Linux/macOS) |
| `trusted_folders.toml` | `cd5b203bbbf3` | 28 | oui |
| `ui_startup_config.json` | `36e2d21ac269` | 6135 | oui |
| `hooks/patterns.txt` | `d6e93989ead5` | 1515 | oui |
| `hooks/token-optimization.ps1` | `c736f9064e21` | 3257 | oui |
| `hooks/token-optimization.sh` | `17f992f34f38` | 3498 | oui (Linux/macOS) |
| `hooks/token-optimization.md` | `532a5aeaa115` | 6676 | oui |
| `hooks/README.md` | `2bee8f2c321f` | 2864 | oui |
| `reports/2026-12-07-analyse-conversations-discussion.md` | `4b75f2e92bad` | 4049 | non (documentation) |
| `tools/analyze-journals.js` | `22e568598ec5` | 7418 | non (documentation) |
| `manifest.toml` | `02586102a7f1` | 2437 | outil (source des fichiers gérés) |
| `.github/workflows/ci.yml` | `cf16cb429d35` | 6561 | outil (CI, jamais déployé) |
| `scripts/import-vibe-config.ps1` | `6894359d704b` | 7646 | outil |
| `scripts/import-vibe-config.sh` | `6d83afdebc14` | 5616 | outil |
| `scripts/sync-to-github.ps1` | `a33e7f57be47` | 7915 | outil |
| `scripts/sync-to-github.sh` | `41262be03ce6` | 5567 | outil |
| `scripts/verify-import.ps1` | `0b30567c68f9` | 9884 | outil |
| `scripts/verify-import.sh` | `f73d3c86af3b` | 8363 | outil |

`.gitattributes` : `* text=auto`, `*.sh text eol=lf`, `*.ps1 text eol=crlf`, `*.toml text`, `*.md text`. Fichiers poussés via l'API GitHub (octets exacts) : `.ps1` stockés en CRLF, `.sh`/`.toml`/`.yml`/`.md` en LF ; un checkout git les sert dans les mêmes fins de ligne.

## 4. Déployé vs portable : comparer sans se tromper

Un fichier local **diffère légitimement** du blob du dépôt. Ne jamais conclure « divergent = corrompu » (ni l'inverse) sans normaliser :

1. **Fins de ligne** : ramener tout en LF avant comparaison (`\r\n` → `\n`).
2. **Placeholders** : le dépôt stocke `__USERPROFILE__`, `__USERPROFILE_ESC__`, `__USERPROFILE_FWD__` ; le déployé contient les chemins résolus (`C:\Users\Arnaud Mallard`, `C:\\Users\\Arnaud Mallard`, `C:/Users/Arnaud Mallard`).
3. **BOM** : un déployé sain n'en a jamais. `EF BB BF` (ou `FF FE`) en tête = fichier cassé pour `tomllib`.

Divergences mesurées (2026-12-09, machine Windows d'Arnaud) :
- `token-optimization.ps1` : blob 3257 (LF, placeholders) → déployé 3350 = +77 CRLF + 2 × résolution `__USERPROFILE__` (15 → 23 caractères).
- `token-optimization.sh` : blob 3498 → déployé 3502 = +1 × résolution `__USERPROFILE_FWD__` (19 → 23 caractères).
- `hooks.toml` : blob 619 → déployé 625 (placeholders résolus).
- Réciproquement : un « dépôt » contenant des chemins résolus est un **déployé repoussé par erreur** → le corriger, pas l'importer.

## 5. Règles d'encodage (l'origine de tout ce chantier)

- `Invalid statement (at line 1, column 1)` sur un fichier visuellement correct = **BOM** (UTF-8 `EF BB BF` ou UTF-16 `FF FE`), pas une erreur de syntaxe. `tomllib` ne retire jamais un BOM : il échoue, et le calque `user-toml` bloque toute la config (cf. issue mistralai/mistral-vibe #1270).
- PowerShell 5.1 : `Set-Content -Encoding utf8` **écrit un BOM** ; `Get-Content` sans `-Encoding UTF8` relit l'UTF-8 sans BOM **en cp1252** → mojibake (`é` → `Ã©`). Écrire : `[IO.File]::WriteAllText($p, $txt, [Text.UTF8Encoding]::new($false))` ; lire : `Get-Content -Raw -Encoding UTF8`.
- Diagnostic premiers octets : `239 187 191` = BOM UTF-8 (cassé) · `255 254` = UTF-16 (cassé) · contenu ASCII attendu = sain.
- Tous les fichiers déployés texte = **UTF-8 strict sans BOM** ; `ui_startup_config.json` est exempté du contrôle mojibake (cache UI régénéré par l'app).
- `verify-import.ps1|.sh` (modes `Pre`/`Post`, exit 0/1) automatisent ces contrôles : depot avant, `~/.vibe` après.

## 6. Historique compilé

### 6.1 Handoff initial — incident `config.toml` (2026-12-09, matin)
Erreur au démarrage de chaque session : `Cannot load the Vibe config. Layer 'user-toml': _build_config_snapshot() failed: Invalid statement (at line 1, column 1)`. Diagnostic (issue #1270, reproduction encodage) : contenu TOML 100 % valide, **BOM en tête** écrit par l'outil d'import. Correctif appliqué par Arnaud via VibeWork (fichier remplacé par la version propre UTF-8 sans BOM, revalidé par `tomllib`). Points du handoff initial : BOM = échec total du calque `user-toml` ; toujours écrire sans BOM ; les `.pre-import.bak` permettent le rollback.

### 6.2 Extension du diagnostic — 9 fichiers corrompus
L'incident `config.toml` n'était que la partie visible. 9 fichiers texte importés étaient corrompus : BOM UTF-8 et/ou double-encodage cp1252 sur `AGENTS.md`, `hooks.toml`, `trusted_folders.toml`, `ui_startup_config.json`, `hooks/patterns.txt`, `hooks/token-optimization.{ps1,md,sh}`, `hooks/README.md`. Les 55 skills étaient intacts (copie binaire). **Cause racine** : `import-vibe-config.ps1` d'origine (PS 5.1) lisait sans `-Encoding` (→ cp1252) et écrivait avec `Set-Content -Encoding utf8` (→ BOM).

### 6.3 Réparation et durcissement (2026-12-09)
- Reconstruction byte-level des 9 fichiers depuis le clone du dépôt (UTF-8 sans BOM, fins de ligne par `.gitattributes`), vérification : 10/10 OK.
- `scripts/import-vibe-config.ps1` et `sync-to-github.ps1` patchés (lecture UTF8 explicite, écriture `WriteAllText` sans BOM) ; création de `scripts/verify-import.ps1` + pendant `.sh` (testés Pre/Post, WSL inclus).
- `README.md` : procédure IA en 7 étapes ; `AGENTS.md` : règle de silence pendant le traitement (interruption uniquement sur erreur, question ou information primordiale).
- Hooks vérifiés fonctionnels : deny/pass/whitelist OK, hook lié et exécuté (journaux), `vibe.log` propre après réparation.

### 6.4 Réorganisation des hooks + fin de l'ancien dépôt (2026-12-09, soir)
`~/.vibe/hooks` contenait une copie locale complète de l'ancien dépôt `vibe-token-optimization` (31 Ko, versions obsolètes), son script de sync legacy (`sync-from-github.ps1`, hot-reload n'ayant jamais fonctionné — dépôt privé, fetch anonyme 404), un `cache/patterns.remote.txt` orphelin et 9 backups `.bak` (33,8 Ko). Nettoyage : suppression de tout cela, conservation du rapport d'analyse et de l'outil d'analyse (déplacés en `hooks/reports/` + `hooks/tools/` localement), tests de non-régression complets (hook deny/pass/whitelist, `verify-import` Post 10/10, `.sh` sous WSL — note : `jq` requis pour la raison du deny sous Linux), puis suppression des backups. L'ancien dépôt GitHub a été supprimé (404).

### 6.5 Leçon anti-pollution (analyse comparative, 2026-12-09, soir)
Avant de « mettre à jour » le dépôt depuis le local, comparaison SHA systématique : le dépôt contenait **déjà** `reports/` et `tools/` à sa racine, en versions **propres** (LF, sans BOM) ; les copies locales étaient les versions **polluées** (BOM + CRLF) issues de l'ancien sync. Verdict : **le dépôt était meilleur — aucun push** (règle : si la version locale est moins bonne, on n'actualise pas). Les copies locales ont été remplacées par les versions du dépôt (SHA vérifiés `4b75f2e92bad`, `22e568598ec5`). Moralité : comparer d'abord, dans les deux sens, avec normalisation (§4) ; les apparements « local plus récent » sont souvent des artefacts de pollution.

### 6.6 Transformation structurelle : manifeste + CI + durcissement (2026-12-09, soir)
Conception par trois modèles d'IA indépendants (Mistral Large, GLM 5.3, DeepSeek V4.1 Flash) sur le même cahier des charges, convergence des trois livrables puis application. **(1) `manifest.toml`** = source unique des fichiers gérés : les 6 scripts n'embarquent plus aucune liste, ils lisent le manifeste (parseurs sans dépendance, tolérants CRLF/BOM en lecture, stricts sur le format) ; manifeste absent/invalide = erreur fatale, aucun fallback. **(2) CI** `.github/workflows/ci.yml` : 2 jobs — ubuntu (tomllib + cohérence manifeste↔dépôt + `verify-import.sh pre` + ShellCheck + PSScriptAnalyzer + scans BOM/mojibake), windows (PS 5.1 réel : verify Pre + import réel + verify Post end-to-end). **(3) Durcissement** : `#Requires -Version 5.1` + `Set-StrictMode` (PS), `set -euo pipefail` complet (bash), préconditions explicites, tolérance « rien à committer » symétrique PS/bash, `$PROFILE` masqué renommé `$userProfile`. Changements de comportement assumés : le verify `.sh` sort les hooks dans l'ordre du manifeste ; le verify `Pre` contrôle le manifeste lui-même (11 lignes) ; le verify `Post` requiert le clone (ou `-Manifest`). Validations avant push : parse PS 0 erreur, verify Pre/Post 11+10 OK sur les deux OS (WSL inclus), import réel vers un `~/.vibe` temporaire avec tailles déployées conformes au §4, tomllib OK sur les 6 TOML racine, scans BOM/mojibake propres.

## 7. Leçons permanentes (résumé exécutable)

1. `Invalid statement at line 1, column 1` = BOM, pas de syntaxe.
2. UTF-8 **sans BOM** partout : `WriteAllText` + `UTF8Encoding($false)` en PS 5.1 ; `sed -i '1s/^\xEF\xBB\xBF//'` en bash.
3. Le dépôt = portable (placeholders + `.gitattributes`) ; le local = déployé (résolu). Comparer via normalisation ; ne jamais repousser le déployé.
4. Vérifier avant ET après : `verify-import -Mode Pre|Post`, `vibe.log`, smoke test des hooks.
5. Une seule source, zéro copie héritée ; backups supprimés après validation.
6. Réfléchir avant d'appliquer : OS (phase 1), état local (phase 2), décision versionnelle (phase 3) — un import n'est jamais un réflexe.
7. `manifest.toml` est la source unique des fichiers gérés : aucune liste dupliquée dans un script ; manifeste absent = erreur fatale (re-pull), jamais de fallback silencieux.
