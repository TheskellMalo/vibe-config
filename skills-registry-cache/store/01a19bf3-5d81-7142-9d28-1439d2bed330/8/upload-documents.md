# Upload de documents dans une note Notion (RÃ¨gle 2)

Quand TheSkell envoie des documents (PDF, images, fichiersâ€¦) et demande une note Notion :

1. RÃ©diger la note normalement (le contenu demandÃ©).
2. Uploader chaque document :
   - `tools.notion.notion_create_file_upload` avec le `filename` ;
   - envoyer exactement une requÃªte POST `multipart/form-data` vers le `upload_url` retournÃ© (champ de formulaire `file`, tous les `upload_headers`) â€” la rÃ©ponse contient un `markdown_source` du type `<file source="file-upload://..." />` ;
   - petit fichier texte : `tools.notion.notion_create_attachment` avec `content` + `filename` suffit.
3. Placer **tous** les documents dans un bloc unique Ã  fond vert, **en bas de page** :

   <callout icon="ðŸ“Ž" color="green_bg">
   Titre descriptif du type Â« Sources â€” supports de la semaine (PDF fournis) Â», adaptÃ© au contexte de la note (dÃ©faut Â« Sources â€” documents fournis Â»)

   <file source="file-upload://...">Nom du fichier</file>

   <file source="file-upload://...">Autre document</file>
   </callout>

4. Toujours en **bas de page**, jamais au milieu ni en haut. Valeur exacte : `green_bg` (fond), pas `green`.
5. Si un upload Ã©choue ou expire : le signaler Ã  TheSkell â€” ne jamais prÃ©tendre qu'un fichier a Ã©tÃ© joint.

Rendu attendu (validÃ© visuellement par TheSkell) : titre du bloc vert, puis liste verticale des fichiers joints (PDF, XML, etc.), chacun sur son propre bloc, tous sur le mÃªme fond vert.

Pour des blocs fichiers **dÃ©jÃ  prÃ©sents** sur la page (non fraÃ®chement uploadÃ©s) â†’ `fichiers-existants.md`.
