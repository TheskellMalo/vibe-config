# Processus d'optimisation des tokens (skills Vibe)

Dernière mise à jour : 2026-12-06. Objectif : minimiser les tokens consommés par les
skills sans perdre de fonctionnalité. Application : 11 skills éclatés + 4 descriptions
raccourcies (voir résultats §4).

## 1. Principe — divulgation progressive

| Niveau | Contenu | Quand en contexte | Coût |
|---|---|---|---|
| 1 | `name` + `description` (frontmatter) | toujours | ~5,3 K tokens pour 53 skills |
| 2 | corps du `SKILL.md` | à l'activation du skill | ~94 K tokens au total (v2) |
| 3 | fichiers support (`references/`, `scripts/`, `assets/`) | lus à la demande via `read_file` | 0 par défaut |

Règle : le niveau 1 doit suffire pour router ; le niveau 2 doit suffire pour exécuter
le workflow principal ; tout le détail va au niveau 3.

## 2. Audit (mesurer avant d'optimiser)

Commandes (PowerShell, depuis `~/.vibe/skills`) :
- taille de chaque `SKILL.md` : `Get-ChildItem . -Recurse -File -Filter 'SKILL.md' | Sort-Object Length -Descending`
- coût total : somme des tailles ÷ 4 ≈ tokens (corps) ; somme des lignes `description:` ÷ 4 ≈ tokens (permanent)
- références cassées : grep des liens `(references|scripts|assets)/…` et test d'existence.

Seuils d'alerte : corps > ~8 Ko (≈ 2 K tokens) → éclater ; description > ~400 cars → raccourcir.

## 3. Méthode d'éclatement d'un gros SKILL.md

1. Lire le SKILL.md en entier. Identifier les sections longues : checklists détaillées,
   exemples complets, tableaux de référence, schémas, commandes, FAQ, matrices.
2. Déplacer ces sections dans `references/<sujet>.md` (contenu repris tel quel).
3. Réécrire le corps en version slim : frontmatter identique, note d'environnement,
   overview 2–4 lignes, workflow condensé (1 ligne par étape), **garde-fous de sécurité
   conservés dans le corps** (consentement, jamais de paiement/appel/upload autonome, PHI,
   divulgation IA), pointeurs explicites « détails : `read_file references/<sujet>.md` ».
4. Ne jamais supprimer de fichier support ; ne pas toucher aux binaires.
5. Valider : frontmatter (name = dossier, clés autorisées, description 1–1024), toutes les
   références résolues, aucun chemin absolu introduit, encodage UTF-8 propre.

## 4. Résultats appliqués le 2026-12-06 (53 skills)

| skill | corps avant | après |
|---|---|---|
| skill-evals | 34 645 o (8 661 t) | 8 632 o (−75 %) |
| pptx | 30 557 o (7 639 t) | 6 700 o (−78 %), desc 1 030→254 cars |
| algorithmic-art | 20 611 o (5 153 t) | 3 746 o (−82 %) |
| audit-support | 17 145 o | 3 649 o (−79 %) |
| financial-statements | 15 004 o | 3 611 o (−76 %), desc 380→246 |
| learn | 13 721 o | 4 413 o (−68 %), desc ~700→265 |
| docker-sandboxes-kits / -env / -lifecycle | 13–17 Ko | 6–8 Ko (−52 à −59 %) |
| docker-sandboxes-network-credentials / docker-build-strategies | ~13 Ko | ~7 Ko (−40/−47 %) |
| docx / xlsx / pdf | corps intacts | descriptions 886→252 / 950→259 / 437→226 |

- Pire activation unitaire : 8 661 t → **3 176 t (−63 %)**.
- Total des corps : 128 722 t → **93 995 t** ; descriptions : 5 820 → **5 290 t**.
- Validation : 53/53 frontmatter OK, 0 référence cassée, 0 collision.

## 5. Pour un futur skill / une mise à jour

- [ ] Mesurer le corps (étape 2). Si > ~8 Ko → éclater (étape 3).
- [ ] Description > ~400 cars → condenser au pur déclencheur « load when… ».
- [ ] Revalider (frontmatter, refs, grep résidus).
- [ ] Régénérer le pack : copier `~/.vibe/skills/*` + `README.md`/`MANIFEST.md` à la racine,
      `Compress-Archive` → `Vibe-Skills-Pack-<date>-v<N>.zip`, vérifier (53 SKILL.md, 53 dossiers),
      pousser dans ce dépôt (`TheskellMalo/skills`) et importer en ligne
      (Contexte → Skills → Importer).
- [ ] Mettre à jour `DEPLOIEMENT.md` (nom du zip, date, tailles).
