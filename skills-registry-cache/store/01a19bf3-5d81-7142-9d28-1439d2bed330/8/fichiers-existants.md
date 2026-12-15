# Fond vert autour de blocs fichiers existants (Notion)

## Contexte

Les blocs `<file>` de Notion **ignorent silencieusement l'attribut `color="..._bg"`** : impossible de colorer individuellement un bloc fichier. Solution validée : englober les fichiers dans un **conteneur à fond vert**.

- Documents fraîchement uploadés → suivre `upload-documents.md` (callout vert + `<file source="file-upload://...">`).
- Blocs fichiers **déjà présents** sur la page (ex. PDF glissés-déposés à la main) → procédure ci-dessous.

## Procédure (validée le 2026-10-23, pages « S1 - Rentrée@ » puis « S2 - Windows10/11 »)

1. Lire la spec : `notion_fetch` avec `id = "notion://docs/notion-flavored-markdown-spec"`.
2. Fetch de la page : `notion_fetch` sur l'ID de la page.
3. Extraire le markdown entre `<content>` et `</content>` (le retour peut être enveloppé : `structured_content` ou `content[].text` en JSON — parser en conséquence).
4. Repérer les blocs fichiers par regex : `/<file [^>]*notion-file-block[^>]*\/>/g`. Les garder **à l'identique** (les sources `notion-file-block://` sont stables et doivent être préservées telles quelles).
5. Englober dans le conteneur vert (callout Règle 2 validé, ou `<quote>` — les deux acceptent les blocs fichiers comme enfants) :

   <callout icon="📎" color="green_bg">
   Titre descriptif (ex. « Sources — supports de la semaine (PDF fournis) »), puis ligne vide, puis un bloc <file> par document, séparés par des lignes vides.
   </callout>

   Variante vérifiée : `<quote color="green_bg">Titre…</quote>` autour de la séquence des `<file />`.
   Titre validé pour les pages de cours TSSR (reprise du style S1) : `📚 <b>Supports PDF de la semaine N</b> — cliquer sur un fichier pour l'ouvrir.` (adapter N au numéro de semaine).
6. Appliquer via **`replace_content`** (et non `update_content`) : `notion_update_page` avec `command = "replace_content"`, `new_str` = contenu modifié, `allow_async = false`. Réaliser fetch → modification → update **dans la même exécution** (pas de transcription manuelle des tags).
7. Vérifier par re-fetch : les `<file>` intacts (même nombre, même ordre) à l'intérieur du conteneur vert. Compter aussi titres/tableaux/callouts avant/après : l'écart doit correspondre exactement à la transformation voulue (ex. S2 : −1 titre « Sources », +1 callout, 8 fichiers conservés) — preuve qu'aucun autre bloc n'a bougé.

## Diagnostic par « oracles » (si un `old_str` ne matche pas)

Test inoffensif à `update_content` : `old_str` = le bloc à tester, `new_str` = le même + un blanc. Lire l'erreur :

- « **No matches found** » → ce bloc n'est pas corrélable sous cette forme ;
- toute autre erreur de validation → le bloc matche (le problème est ailleurs).

Constaté le 2026-10-23 : les blocs **texte/titres matchent** normalement ; seuls les **blocs `<file>` ne matchent jamais**, quelle que soit la forme testée (params complets, `&` vs `&amp;`, sans params, sans espace avant `/>`).

## Pièges rencontrés (à éviter)

- `update_content` avec `old_str` = le tag `<file ... />` exact du fetch → **« No matches found** », même avec les échappements testés : le moteur de matching utilise une forme canonique interne différente du rendu du fetch. **Contourner avec `replace_content`** (round-trip complet).
- Conteneur construit **en deux opérations** (ouverture puis fermeture) → erreur « Trailing unclosed Notion Markdown vNext tags were auto-closed » et l'appel échoue **sans rien appliquer**. Un conteneur qui englobe des blocs existants ne se construit jamais par morceaux → une seule opération ; comme les `<file>` ne matchent pas, c'est `replace_content` qui tranche.
- Un **oracle qui réussit modifie réellement la page** : ne tester que des changements de blanc inoffensifs, écrasés par le `replace_content` final.
- `color="green_bg"` directement sur `<file>` : **silencieusement abandonné** par Notion. Toujours confirmer par un re-fetch que l'attribut n'a pas été conservé avant d'annoncer un succès.
- Underscores échappés dans le markdown stocké (`ITE7\_Chp1.pdf`) : ne jamais retaper les tags à la main — toujours les extraire du fetch et les modifier par programme.
- Après chaque `replace_content` : vérifier que le **nombre de fichiers est identique** avant/après (aucune perte de pièces jointes).
