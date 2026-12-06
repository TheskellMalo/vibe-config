---
name: notion-conventions
description: 'Load this skill whenever the user works on Notion pages or notes (creating,
  nesting pages, writing notes from documents). Enforces five mandatory style rules:
  nested sub-pages must be placed with a red background (red_bg) in the page body
  only, sources or documents added at the end of a page must be placed inside a green-background
  block (green_bg), command lists must use the two-line layout (commande / — explication
  ▸ arguments) instead of wide tables, headings must never be numbered, and pages
  must be created full-width with tables spanning the page width (fit-page-width +
  explicit colgroup). All rules apply systematically without being asked.'
metadata:
  source: ai-registry
  skill_id: 01a19bf3-5d81-7142-9d28-1439d2bed330
  version: '8'
---

# Notion — Conventions de TheSkell

Règles de mise en forme **obligatoires** pour toute création ou modification de page Notion. Application **systématique, sans intervention ni rappel** de TheSkell.

## Prérequis (avant tout contenu)

1. Lire la spec Markdown Notion : `tools.notion.notion_fetch` avec `id = "notion://docs/notion-flavored-markdown-spec"`.
2. Ne jamais inventer de syntaxe HTML/Markdown hors spec.
3. Notes en français si TheSkell ne précise pas de langue.

## Vue d'ensemble

| # | Règle | Mot-clé |
|---|---|---|
| 1 | Sous-pages imbriquées → **fond rouge** dans le corps de page (jamais dans le Plan) | `red_bg` |
| 2 | Sources & documents en bas de page → **fond vert** | `green_bg` |
| 3 | Commandes → **format 2 lignes**, jamais de grand tableau | `— explication ▸` |
| 4 | Titres → **jamais numérotés** | `0.` `1.` interdits |
| 5 | Pages en **full width** (sauf description/résumé) · tableaux qui exploitent la largeur | `full_width` |

---

## Règle 1 — Sous-pages : fond rouge 🔴

**Quoi** : chaque sous-page placée sur sa page parent porte un **fond rouge**, même si TheSkell n'en parle pas.

**Comment** :
1. Créer la sous-page : `tools.notion.notion_create_pages`, `parent` = la page parent.
2. La référencer dans le **corps** de la page parent : `<page url="<url de la sous-page>" color="red_bg">Titre</page>`. Chaque bloc `<page>` imbriqué porte `color="red_bg"`, valeur exacte (fond) — jamais `red` (texte) ni un autre fond.

**Pièges** :
- **Plan/outline** : `red_bg` s'applique **uniquement** aux blocs `<page>` dans le corps de la page. Jamais sur un heading (H1/H2/H3/H4, toggle ou non), ni sur aucun élément du volet **Plan** à droite de Notion : les titres colorés remontent en couleur dans ce volet. Le rouge doit rester invisible depuis le Plan.
- **Création** : une page créée avec `parent` apparaît **automatiquement** en bas de la page parent, sans couleur. Pas moyen d'insérer un nouveau bloc `<page url=...>` par `insert_content` (Notion le refuse) : la colorer via `update_content` sur la page parent, en remplaçant le bloc `<page url="...">` existant par sa version `color="red_bg"`.
- **Édition d'une page existante** : conserver les blocs `<page url="...">` existants — leur omission peut supprimer la sous-page si `allow_deleting_content` est autorisé.

## Règle 2 — Sources & documents : bloc vert en bas de page 🟢

**Quoi** : tout ajout en fin de page — bloc « Sources » (liens, références, citations de documentation) ou documents joints — va dans un bloc à **fond vert**, en **bas de page**. Jamais au milieu ni en haut. Valeur exacte : `green_bg` (fond), pas `green`.

**Comment** :
- **Sources** : encapsuler directement le bloc Sources dans `<callout icon="🌐" color="green_bg">` avec un titre descriptif.
- **Documents envoyés** (PDF, images, fichiers…) : procédure complète → `upload-documents.md`. Rendu final : un bloc unique `<callout icon="📎" color="green_bg">` en bas de page — ligne 1 = titre descriptif (défaut « Sources — documents fournis »), ligne vide, puis un bloc `<file source="file-upload://...">Nom du fichier</file>` par document, séparés par des lignes vides.
- **Fichiers déjà présents** sur la page (colorer un conteneur vert autour de blocs existants) → `fichiers-existants.md`.

**Piège** : si un upload échoue ou expire → le signaler à TheSkell — **ne jamais prétendre** qu'un fichier a été joint.

## Règle 3 — Lister des commandes : format 2 lignes 🛠️

**Quoi** : pour toute page listant des commandes (Docker, CLI, procédures), **pas de grand tableau multi-colonnes** (Commande | Explication | Arguments). Une commande = **un bloc de 2 lignes** dans le même élément de liste.

**Format** :
1. **1ʳᵉ ligne** — la commande en gras + code inline (`<b><code>…</code></b>`), suivie d'un retour à la ligne forcé (backslash `\` en fin de ligne).
2. **2ᵉ ligne** — `— ` + explication (premier mot en minuscule), puis ` <span color="gray">▸</span> ` + les arguments courants, séparés par `·` s'il y en a plusieurs.

```markdown
- <b><code>docker swarm init</code></b>\
— transforme la machine en <b>manager</b> (chef d'orchestre du cluster) <span color="gray">▸</span> <b><code>--advertise-addr *IP*</code></b> indispensable si la machine a plusieurs interfaces réseau
```

- Sans arguments : s'arrêter après l'explication, sans `▸`.
- Placeholders en italique asterisks (`*IP*`, `*service*`).
- **Tout le contenu est conservé** : on change le contenant, jamais le contenu.
- Variantes du même esprit selon le contenu : comparaisons en paires contrastées (`- 🐳 <code>docker run</code> … → 🐝 <code>docker stack deploy</code> …`), incorrect vs correct (`- ❌ … → ✅ …`), check-lists en liste **numérotée** au même format, vocabulaire / clés de config au même format 2 lignes.

## Règle 4 — Titres jamais numérotés 🚫🔢

**Quoi** : à la création comme à la modification d'une page, aucun titre de page et aucun heading (H1/H2/H3/H4, toggle ou non) ne porte de **numérotation de section**.

- ❌ Interdit : `# 1. Les 3 questions`, `## 2.1 Le DN`, `## Étape 3 — DNS`
- ✅ Autorisé : `# Les 3 questions`, `## Le DN`, `## DNS et certificats`
- Emoji d'illustration en tête de titre autorisé (`# 🔐 Les 3 questions`).
- L'ordre de lecture est porté par la **position** des headings, pas par des numéros ; Notion génère le plan automatiquement dans le volet de droite.
- Exception : un numéro qui fait partie du **nom propre** d'un objet (ex. `HTTP/2`, `RFC 6749`, `IPv6`, un nom de version).

## Règle 5 — Full width & tableaux larges 📐

**Pages** :
- **Création** : activer le **full width** dès la création, sauf si la page sert de description ou de résumé général d'un contenu plus large (page de synthèse, présentation d'une ressource) → largeur par défaut dans ce cas uniquement.
- **Édition d'une page existante** : si TheSkell ne dit rien, conserver son réglage actuel ; ne basculer en full width que sur demande ou à la création.
- Réflexe : page qui **héberge le contenu** (cours, doc détaillée, TP) → full width · page qui **décrit ou résume** une autre ressource → largeur standard.

**Nouveau tableau** (full width ou non) : exploiter au maximum la largeur de la page — colonnes dimensionnées pour remplir l'espace, sans colonne inutilement étroite qui laisse un grand vide à droite.

**Élargir des tableaux existants** (leçon validée le 02/12/2026 sur « Le Livre de l'Adûnaïque ») :
- Un tableau « pipe » Markdown ne porte **aucune largeur** : le convertir en `<table fit-page-width="true" header-row="true">` avec `<tr>/<th>/<td>`.
- **`fit-page-width="true"` seul ne suffit pas** : sans `<colgroup>`, Notion rend les colonnes étroites. Toujours ajouter un `<colgroup>` avec des largeurs explicites par colonne.
- Calcul des largeurs : longueur maximale du texte de chaque colonne, répartie proportionnellement sur un total ~1000 px, minimum ~100 px par colonne. Ne jamais laisser de largeur `0`/auto, et **ne pas supprimer le colgroup** (le rendu redevient étroit) : pour rééquilibrer, recalculer les largeurs.
- Le nombre de `<col>` doit **exactement** correspondre au nombre de colonnes du tableau (vérifier après application).
- Application via `update_content` : **par petits lots synchrones** (5 opérations max), jamais `allow_async: true` sur des lots volumineux (la tâche s'enlise à mi-chemin sans erreur).
- **Ancres uniques obligatoires** : des dizaines de tableaux peuvent partager la même balise d'ouverture et la même première cellule (ex. « Mot »). Étendre `old_str` ligne par ligne dans le bloc jusqu'à ce qu'il n'y ait plus qu'une seule occurrence, sinon l'opération échoue (« multiple matches ») ou se colle sur le mauvais tableau.

**Exemples de référence** (workspace Notion de TheSkell) :
- ✅ Contenu en full width + tableau large : « S3 - Fondamentaux TCP/IP », « S2 - Windows10/11 » — colonne de texte principale qui remplit l'espace, aucun tableau étriqué à gauche.
- ✅ Exception respectée : « Présentation » (Beszel) — page qui décrit/résume un projet plus large, en largeur par défaut.

---

## Général

- Sous-pages **et** documents dans la même page → appliquer les règles 1 et 2 ensemble.
- Ces couleurs priment sur tout autre choix de style, sauf couleur explicitement demandée par TheSkell pour la page concernée.
- **Jamais de sommaire manuel** (bloc « Table des matières » ou liste de liens internes en début de page) : structurer avec des headings (H1/H2/H3) — Notion génère le plan dans le volet de droite.

**Réflexe Notion en une ligne** : `red_bg` pour les sous-pages (corps de page uniquement) · `green_bg` pour les sources en bas · 2 lignes pour les commandes · jamais de numéros dans les titres · jamais de couleur de fond sur un heading (le rouge ne doit jamais apparaître dans le Plan) · jamais de sommaire manuel · full width à la création (sauf page de description/résumé) · tableaux qui exploitent toute la largeur (`fit-page-width` **+** colgroup explicite proportionnel au contenu).

## Fichiers d'appui

- `upload-documents.md` — procédure d'upload de documents envoyés (Règle 2).
- `fichiers-existants.md` — fond vert autour de blocs fichiers déjà présents sur une page (Règle 2) : conteneur, round-trip `replace_content`, pièges.
