---
name: notion-conventions
description: 'Load this skill whenever the user works on Notion pages or notes (creating,
  nesting pages, writing notes from documents). Enforces five mandatory style rules:
  nested sub-pages must be placed with a red background (red_bg) in the page body
  only, sources or documents added at the end of a page must be placed inside a green-background
  block (green_bg), command lists must use the two-line layout (commande / â€” explication
  â–¸ arguments) instead of wide tables, headings must never be numbered, and pages
  must be created full-width with tables spanning the page width (fit-page-width +
  explicit colgroup). All rules apply systematically without being asked.'
metadata:
  source: ai-registry
  skill_id: 01a19bf3-5d81-7142-9d28-1439d2bed330
  version: '8'
---

# Notion â€” Conventions de TheSkell

RÃ¨gles de mise en forme **obligatoires** pour toute crÃ©ation ou modification de page Notion. Application **systÃ©matique, sans intervention ni rappel** de TheSkell.

## PrÃ©requis (avant tout contenu)

1. Lire la spec Markdown Notion : `tools.notion.notion_fetch` avec `id = "notion://docs/notion-flavored-markdown-spec"`.
2. Ne jamais inventer de syntaxe HTML/Markdown hors spec.
3. Notes en franÃ§ais si TheSkell ne prÃ©cise pas de langue.

## Vue d'ensemble

| # | RÃ¨gle | Mot-clÃ© |
|---|---|---|
| 1 | Sous-pages imbriquÃ©es â†’ **fond rouge** dans le corps de page (jamais dans le Plan) | `red_bg` |
| 2 | Sources & documents en bas de page â†’ **fond vert** | `green_bg` |
| 3 | Commandes â†’ **format 2 lignes**, jamais de grand tableau | `â€” explication â–¸` |
| 4 | Titres â†’ **jamais numÃ©rotÃ©s** | `0.` `1.` interdits |
| 5 | Pages en **full width** (sauf description/rÃ©sumÃ©) Â· tableaux qui exploitent la largeur | `full_width` |

---

## RÃ¨gle 1 â€” Sous-pages : fond rouge ðŸ”´

**Quoi** : chaque sous-page placÃ©e sur sa page parent porte un **fond rouge**, mÃªme si TheSkell n'en parle pas.

**Comment** :
1. CrÃ©er la sous-page : `tools.notion.notion_create_pages`, `parent` = la page parent.
2. La rÃ©fÃ©rencer dans le **corps** de la page parent : `<page url="<url de la sous-page>" color="red_bg">Titre</page>`. Chaque bloc `<page>` imbriquÃ© porte `color="red_bg"`, valeur exacte (fond) â€” jamais `red` (texte) ni un autre fond.

**PiÃ¨ges** :
- **Plan/outline** : `red_bg` s'applique **uniquement** aux blocs `<page>` dans le corps de la page. Jamais sur un heading (H1/H2/H3/H4, toggle ou non), ni sur aucun Ã©lÃ©ment du volet **Plan** Ã  droite de Notion : les titres colorÃ©s remontent en couleur dans ce volet. Le rouge doit rester invisible depuis le Plan.
- **CrÃ©ation** : une page crÃ©Ã©e avec `parent` apparaÃ®t **automatiquement** en bas de la page parent, sans couleur. Pas moyen d'insÃ©rer un nouveau bloc `<page url=...>` par `insert_content` (Notion le refuse) : la colorer via `update_content` sur la page parent, en remplaÃ§ant le bloc `<page url="...">` existant par sa version `color="red_bg"`.
- **Ã‰dition d'une page existante** : conserver les blocs `<page url="...">` existants â€” leur omission peut supprimer la sous-page si `allow_deleting_content` est autorisÃ©.

## RÃ¨gle 2 â€” Sources & documents : bloc vert en bas de page ðŸŸ¢

**Quoi** : tout ajout en fin de page â€” bloc Â« Sources Â» (liens, rÃ©fÃ©rences, citations de documentation) ou documents joints â€” va dans un bloc Ã  **fond vert**, en **bas de page**. Jamais au milieu ni en haut. Valeur exacte : `green_bg` (fond), pas `green`.

**Comment** :
- **Sources** : encapsuler directement le bloc Sources dans `<callout icon="ðŸŒ" color="green_bg">` avec un titre descriptif.
- **Documents envoyÃ©s** (PDF, images, fichiersâ€¦) : procÃ©dure complÃ¨te â†’ `upload-documents.md`. Rendu final : un bloc unique `<callout icon="ðŸ“Ž" color="green_bg">` en bas de page â€” ligne 1 = titre descriptif (dÃ©faut Â« Sources â€” documents fournis Â»), ligne vide, puis un bloc `<file source="file-upload://...">Nom du fichier</file>` par document, sÃ©parÃ©s par des lignes vides.
- **Fichiers dÃ©jÃ  prÃ©sents** sur la page (colorer un conteneur vert autour de blocs existants) â†’ `fichiers-existants.md`.

**PiÃ¨ge** : si un upload Ã©choue ou expire â†’ le signaler Ã  TheSkell â€” **ne jamais prÃ©tendre** qu'un fichier a Ã©tÃ© joint.

## RÃ¨gle 3 â€” Lister des commandes : format 2 lignes ðŸ› ï¸

**Quoi** : pour toute page listant des commandes (Docker, CLI, procÃ©dures), **pas de grand tableau multi-colonnes** (Commande | Explication | Arguments). Une commande = **un bloc de 2 lignes** dans le mÃªme Ã©lÃ©ment de liste.

**Format** :
1. **1Ê³áµ‰ ligne** â€” la commande en gras + code inline (`<b><code>â€¦</code></b>`), suivie d'un retour Ã  la ligne forcÃ© (backslash `\` en fin de ligne).
2. **2áµ‰ ligne** â€” `â€” ` + explication (premier mot en minuscule), puis ` <span color="gray">â–¸</span> ` + les arguments courants, sÃ©parÃ©s par `Â·` s'il y en a plusieurs.

```markdown
- <b><code>docker swarm init</code></b>\
â€” transforme la machine en <b>manager</b> (chef d'orchestre du cluster) <span color="gray">â–¸</span> <b><code>--advertise-addr *IP*</code></b> indispensable si la machine a plusieurs interfaces rÃ©seau
```

- Sans arguments : s'arrÃªter aprÃ¨s l'explication, sans `â–¸`.
- Placeholders en italique asterisks (`*IP*`, `*service*`).
- **Tout le contenu est conservÃ©** : on change le contenant, jamais le contenu.
- Variantes du mÃªme esprit selon le contenu : comparaisons en paires contrastÃ©es (`- ðŸ³ <code>docker run</code> â€¦ â†’ ðŸ <code>docker stack deploy</code> â€¦`), incorrect vs correct (`- âŒ â€¦ â†’ âœ… â€¦`), check-lists en liste **numÃ©rotÃ©e** au mÃªme format, vocabulaire / clÃ©s de config au mÃªme format 2 lignes.

## RÃ¨gle 4 â€” Titres jamais numÃ©rotÃ©s ðŸš«ðŸ”¢

**Quoi** : Ã  la crÃ©ation comme Ã  la modification d'une page, aucun titre de page et aucun heading (H1/H2/H3/H4, toggle ou non) ne porte de **numÃ©rotation de section**.

- âŒ Interdit : `# 1. Les 3 questions`, `## 2.1 Le DN`, `## Ã‰tape 3 â€” DNS`
- âœ… AutorisÃ© : `# Les 3 questions`, `## Le DN`, `## DNS et certificats`
- Emoji d'illustration en tÃªte de titre autorisÃ© (`# ðŸ” Les 3 questions`).
- L'ordre de lecture est portÃ© par la **position** des headings, pas par des numÃ©ros ; Notion gÃ©nÃ¨re le plan automatiquement dans le volet de droite.
- Exception : un numÃ©ro qui fait partie du **nom propre** d'un objet (ex. `HTTP/2`, `RFC 6749`, `IPv6`, un nom de version).

## RÃ¨gle 5 â€” Full width & tableaux larges ðŸ“

**Pages** :
- **CrÃ©ation** : activer le **full width** dÃ¨s la crÃ©ation, sauf si la page sert de description ou de rÃ©sumÃ© gÃ©nÃ©ral d'un contenu plus large (page de synthÃ¨se, prÃ©sentation d'une ressource) â†’ largeur par dÃ©faut dans ce cas uniquement.
- **Ã‰dition d'une page existante** : si TheSkell ne dit rien, conserver son rÃ©glage actuel ; ne basculer en full width que sur demande ou Ã  la crÃ©ation.
- RÃ©flexe : page qui **hÃ©berge le contenu** (cours, doc dÃ©taillÃ©e, TP) â†’ full width Â· page qui **dÃ©crit ou rÃ©sume** une autre ressource â†’ largeur standard.

**Nouveau tableau** (full width ou non) : exploiter au maximum la largeur de la page â€” colonnes dimensionnÃ©es pour remplir l'espace, sans colonne inutilement Ã©troite qui laisse un grand vide Ã  droite.

**Ã‰largir des tableaux existants** (leÃ§on validÃ©e le 02/12/2026 sur Â« Le Livre de l'AdÃ»naÃ¯que Â») :
- Un tableau Â« pipe Â» Markdown ne porte **aucune largeur** : le convertir en `<table fit-page-width="true" header-row="true">` avec `<tr>/<th>/<td>`.
- **`fit-page-width="true"` seul ne suffit pas** : sans `<colgroup>`, Notion rend les colonnes Ã©troites. Toujours ajouter un `<colgroup>` avec des largeurs explicites par colonne.
- Calcul des largeurs : longueur maximale du texte de chaque colonne, rÃ©partie proportionnellement sur un total ~1000 px, minimum ~100 px par colonne. Ne jamais laisser de largeur `0`/auto, et **ne pas supprimer le colgroup** (le rendu redevient Ã©troit) : pour rÃ©Ã©quilibrer, recalculer les largeurs.
- Le nombre de `<col>` doit **exactement** correspondre au nombre de colonnes du tableau (vÃ©rifier aprÃ¨s application).
- Application via `update_content` : **par petits lots synchrones** (5 opÃ©rations max), jamais `allow_async: true` sur des lots volumineux (la tÃ¢che s'enlise Ã  mi-chemin sans erreur).
- **Ancres uniques obligatoires** : des dizaines de tableaux peuvent partager la mÃªme balise d'ouverture et la mÃªme premiÃ¨re cellule (ex. Â« Mot Â»). Ã‰tendre `old_str` ligne par ligne dans le bloc jusqu'Ã  ce qu'il n'y ait plus qu'une seule occurrence, sinon l'opÃ©ration Ã©choue (Â« multiple matches Â») ou se colle sur le mauvais tableau.

**Exemples de rÃ©fÃ©rence** (workspace Notion de TheSkell) :
- âœ… Contenu en full width + tableau large : Â« S3 - Fondamentaux TCP/IP Â», Â« S2 - Windows10/11 Â» â€” colonne de texte principale qui remplit l'espace, aucun tableau Ã©triquÃ© Ã  gauche.
- âœ… Exception respectÃ©e : Â« PrÃ©sentation Â» (Beszel) â€” page qui dÃ©crit/rÃ©sume un projet plus large, en largeur par dÃ©faut.

---

## GÃ©nÃ©ral

- Sous-pages **et** documents dans la mÃªme page â†’ appliquer les rÃ¨gles 1 et 2 ensemble.
- Ces couleurs priment sur tout autre choix de style, sauf couleur explicitement demandÃ©e par TheSkell pour la page concernÃ©e.
- **Jamais de sommaire manuel** (bloc Â« Table des matiÃ¨res Â» ou liste de liens internes en dÃ©but de page) : structurer avec des headings (H1/H2/H3) â€” Notion gÃ©nÃ¨re le plan dans le volet de droite.

**RÃ©flexe Notion en une ligne** : `red_bg` pour les sous-pages (corps de page uniquement) Â· `green_bg` pour les sources en bas Â· 2 lignes pour les commandes Â· jamais de numÃ©ros dans les titres Â· jamais de couleur de fond sur un heading (le rouge ne doit jamais apparaÃ®tre dans le Plan) Â· jamais de sommaire manuel Â· full width Ã  la crÃ©ation (sauf page de description/rÃ©sumÃ©) Â· tableaux qui exploitent toute la largeur (`fit-page-width` **+** colgroup explicite proportionnel au contenu).

## Fichiers d'appui

- `upload-documents.md` â€” procÃ©dure d'upload de documents envoyÃ©s (RÃ¨gle 2).
- `fichiers-existants.md` â€” fond vert autour de blocs fichiers dÃ©jÃ  prÃ©sents sur une page (RÃ¨gle 2) : conteneur, round-trip `replace_content`, piÃ¨ges.
