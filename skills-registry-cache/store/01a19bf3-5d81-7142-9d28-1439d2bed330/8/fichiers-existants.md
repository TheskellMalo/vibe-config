# Fond vert autour de blocs fichiers existants (Notion)

## Contexte

Les blocs `<file>` de Notion **ignorent silencieusement l'attribut `color="..._bg"`** : impossible de colorer individuellement un bloc fichier. Solution validÃ©e : englober les fichiers dans un **conteneur Ã  fond vert**.

- Documents fraÃ®chement uploadÃ©s â†’ suivre `upload-documents.md` (callout vert + `<file source="file-upload://...">`).
- Blocs fichiers **dÃ©jÃ  prÃ©sents** sur la page (ex. PDF glissÃ©s-dÃ©posÃ©s Ã  la main) â†’ procÃ©dure ci-dessous.

## ProcÃ©dure (validÃ©e le 2026-10-23, pages Â« S1 - RentrÃ©e@ Â» puis Â« S2 - Windows10/11 Â»)

1. Lire la spec : `notion_fetch` avec `id = "notion://docs/notion-flavored-markdown-spec"`.
2. Fetch de la page : `notion_fetch` sur l'ID de la page.
3. Extraire le markdown entre `<content>` et `</content>` (le retour peut Ãªtre enveloppÃ© : `structured_content` ou `content[].text` en JSON â€” parser en consÃ©quence).
4. RepÃ©rer les blocs fichiers par regex : `/<file [^>]*notion-file-block[^>]*\/>/g`. Les garder **Ã  l'identique** (les sources `notion-file-block://` sont stables et doivent Ãªtre prÃ©servÃ©es telles quelles).
5. Englober dans le conteneur vert (callout RÃ¨gle 2 validÃ©, ou `<quote>` â€” les deux acceptent les blocs fichiers comme enfants) :

   <callout icon="ðŸ“Ž" color="green_bg">
   Titre descriptif (ex. Â« Sources â€” supports de la semaine (PDF fournis) Â»), puis ligne vide, puis un bloc <file> par document, sÃ©parÃ©s par des lignes vides.
   </callout>

   Variante vÃ©rifiÃ©e : `<quote color="green_bg">Titreâ€¦</quote>` autour de la sÃ©quence des `<file />`.
   Titre validÃ© pour les pages de cours TSSR (reprise du style S1) : `ðŸ“š <b>Supports PDF de la semaine N</b> â€” cliquer sur un fichier pour l'ouvrir.` (adapter N au numÃ©ro de semaine).
6. Appliquer via **`replace_content`** (et non `update_content`) : `notion_update_page` avec `command = "replace_content"`, `new_str` = contenu modifiÃ©, `allow_async = false`. RÃ©aliser fetch â†’ modification â†’ update **dans la mÃªme exÃ©cution** (pas de transcription manuelle des tags).
7. VÃ©rifier par re-fetch : les `<file>` intacts (mÃªme nombre, mÃªme ordre) Ã  l'intÃ©rieur du conteneur vert. Compter aussi titres/tableaux/callouts avant/aprÃ¨s : l'Ã©cart doit correspondre exactement Ã  la transformation voulue (ex. S2 : âˆ’1 titre Â« Sources Â», +1 callout, 8 fichiers conservÃ©s) â€” preuve qu'aucun autre bloc n'a bougÃ©.

## Diagnostic par Â« oracles Â» (si un `old_str` ne matche pas)

Test inoffensif Ã  `update_content` : `old_str` = le bloc Ã  tester, `new_str` = le mÃªme + un blanc. Lire l'erreur :

- Â« **No matches found** Â» â†’ ce bloc n'est pas corrÃ©lable sous cette forme ;
- toute autre erreur de validation â†’ le bloc matche (le problÃ¨me est ailleurs).

ConstatÃ© le 2026-10-23 : les blocs **texte/titres matchent** normalement ; seuls les **blocs `<file>` ne matchent jamais**, quelle que soit la forme testÃ©e (params complets, `&` vs `&amp;`, sans params, sans espace avant `/>`).

## PiÃ¨ges rencontrÃ©s (Ã  Ã©viter)

- `update_content` avec `old_str` = le tag `<file ... />` exact du fetch â†’ **Â« No matches found** Â», mÃªme avec les Ã©chappements testÃ©s : le moteur de matching utilise une forme canonique interne diffÃ©rente du rendu du fetch. **Contourner avec `replace_content`** (round-trip complet).
- Conteneur construit **en deux opÃ©rations** (ouverture puis fermeture) â†’ erreur Â« Trailing unclosed Notion Markdown vNext tags were auto-closed Â» et l'appel Ã©choue **sans rien appliquer**. Un conteneur qui englobe des blocs existants ne se construit jamais par morceaux â†’ une seule opÃ©ration ; comme les `<file>` ne matchent pas, c'est `replace_content` qui tranche.
- Un **oracle qui rÃ©ussit modifie rÃ©ellement la page** : ne tester que des changements de blanc inoffensifs, Ã©crasÃ©s par le `replace_content` final.
- `color="green_bg"` directement sur `<file>` : **silencieusement abandonnÃ©** par Notion. Toujours confirmer par un re-fetch que l'attribut n'a pas Ã©tÃ© conservÃ© avant d'annoncer un succÃ¨s.
- Underscores Ã©chappÃ©s dans le markdown stockÃ© (`ITE7\_Chp1.pdf`) : ne jamais retaper les tags Ã  la main â€” toujours les extraire du fetch et les modifier par programme.
- AprÃ¨s chaque `replace_content` : vÃ©rifier que le **nombre de fichiers est identique** avant/aprÃ¨s (aucune perte de piÃ¨ces jointes).
