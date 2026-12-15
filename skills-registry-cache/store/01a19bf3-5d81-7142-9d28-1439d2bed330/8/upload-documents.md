# Upload de documents dans une note Notion (Règle 2)

Quand TheSkell envoie des documents (PDF, images, fichiers…) et demande une note Notion :

1. Rédiger la note normalement (le contenu demandé).
2. Uploader chaque document :
   - `tools.notion.notion_create_file_upload` avec le `filename` ;
   - envoyer exactement une requête POST `multipart/form-data` vers le `upload_url` retourné (champ de formulaire `file`, tous les `upload_headers`) — la réponse contient un `markdown_source` du type `<file source="file-upload://..." />` ;
   - petit fichier texte : `tools.notion.notion_create_attachment` avec `content` + `filename` suffit.
3. Placer **tous** les documents dans un bloc unique à fond vert, **en bas de page** :

   <callout icon="📎" color="green_bg">
   Titre descriptif du type « Sources — supports de la semaine (PDF fournis) », adapté au contexte de la note (défaut « Sources — documents fournis »)

   <file source="file-upload://...">Nom du fichier</file>

   <file source="file-upload://...">Autre document</file>
   </callout>

4. Toujours en **bas de page**, jamais au milieu ni en haut. Valeur exacte : `green_bg` (fond), pas `green`.
5. Si un upload échoue ou expire : le signaler à TheSkell — ne jamais prétendre qu'un fichier a été joint.

Rendu attendu (validé visuellement par TheSkell) : titre du bloc vert, puis liste verticale des fichiers joints (PDF, XML, etc.), chacun sur son propre bloc, tous sur le même fond vert.

Pour des blocs fichiers **déjà présents** sur la page (non fraîchement uploadés) → `fichiers-existants.md`.
