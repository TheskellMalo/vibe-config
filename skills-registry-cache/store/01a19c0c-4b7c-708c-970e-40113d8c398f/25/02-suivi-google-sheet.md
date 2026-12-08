# 02 â€” Suivi Google Sheets (mÃ©thode Â« feuille fusion Â»)

## ðŸ“‹ Structure de rÃ©fÃ©rence

En-tÃªte (âš ï¸ la colonne Â« NumÃ©ro Â» contient un **espace final**) :  
`Entreprise | Lieu | Contact | NumÃ©ro  | Ã‰tat | Date de candidature | Notes`

- **Ã‰tat** (vocabulaire d'Arnaud) : `EnvoyÃ©`, `Pas envoyÃ©`, `Aucun Recrutement`, `RÃ©ponse nÃ©gative`, `Pas de rÃ©ponse`, `Pas de service`, `Pas de contact`, `Ã‰chec envoi` (ajout validÃ© par Arnaud le 09/11/2026 : envoi rÃ©el qui a rebondi â€” utilisÃ© par la procÃ©dure 03 pour les bounces).
- **`Pas de service`** (sÃ©mantique arrÃªtÃ©e le 04/12/2026) : structure sans service en interne â€” **association, auto-entrepreneur ou trÃ¨s petite structure**. AttribuÃ© dÃ¨s la liste (pas d'envoi, voir `01`) ou aprÃ¨s une rÃ©ponse qui rÃ©vÃ¨le la nature de la structure (voir `03`).
- **Dates** : tout au format `JJ/MM/AAAA` sans heure (ex. `30/10/2026`), **y compris la colonne Â« Date de candidature Â»** â€” demandÃ© par Arnaud le 02/11/2026 pour tous les fichiers de suivi. Les exports Drive (`2026-10-30 00:00:00`) sont convertis en `30/10/2026`.
- Les cellules vides apparaissent en `nan` dans l'export CSV Drive : les traiter comme vides, ne jamais Ã©crire Â« nan Â».
- L'ID de la feuille, les lignes protÃ©gÃ©es et les paires de correspondance sont dÃ©finis dans `metiers/<mÃ©tier>/PROFIL.md`.

## ðŸ”Œ AccÃ¨s Drive : uniquement en direct

**RÃ¨gle d'Arnaud (19/11/2026) : ne jamais passer par Zernio pour le Drive.** Tout accÃ¨s Drive (recherche, lecture, copie, Ã©criture) se fait via le connecteur direct `google_drive_mcp` ; tout envoi d'email via `gmail`. Ne pas tenter de lire, chercher ou Ã©crire sur le Drive via Zernio, mÃªme pour gagner du temps.

## ðŸ”’ Limitation technique majeure

`google_drive_mcp` est en **lecture seule sur les fichiers existants** (search, read, download, metadata, permissions, create, copy, list â€” **aucun update**). ConsÃ©quences :

- **Impossible** d'ajouter/modifier des lignes directement dans la feuille de suivi.
- **Impossible** de supprimer ou renommer un fichier Drive.
- Les fichiers supprimÃ©s restent **lisibles depuis la corbeille via leur ID**.

## ðŸ§© MÃ©thode Â« feuille fusion Â» (validÃ©e)

1. Relire la feuille principale (`read_file_content`), parser le CSV (champs quotÃ©s, parser Ã  Ã©tats).
2. **Fusionner** : lignes existantes conservÃ©es + entreprises dÃ©jÃ  suivies **mises Ã  jour** (pas dupliquÃ©es) + nouvelles lignes ajoutÃ©es.
  - Correspondance par **nom normalisÃ©** (minuscules, sans accents ni ponctuation) + paires explicites du PROFIL mÃ©tier.
  - Ligne existante relancÃ©e : Ã‰tat â†’ `EnvoyÃ©`, Contact complÃ©tÃ© si vide, Date derniÃ¨re â†’ `JJ/MM/AAAA`, note conservÃ©e + `; relance auto JJ/MM/AAAA (modÃ¨le X)`. **Garder la Date de candidature d'origine.** Ne jamais toucher aux lignes protÃ©gÃ©es listÃ©es dans le PROFIL.
3. CrÃ©er la feuille fusion : `create_file` avec `text_content` = CSV, `content_mime_type: 'text/csv'` (conversion auto en Google Sheet), titre `Liste des candidatures - fusion (JJ-MM-AAAA)`, dans le dossier Drive d'Arnaud (ID dans le PROFIL).
4. Arnaud copie-colle ensuite : `Ctrl+A`/`Ctrl+C` dans la fusion â†’ tout sÃ©lectionner et vider la feuille principale â†’ coller en A1 (`Ctrl+Shift+V` pour garder les mises en forme).

## ðŸ“ LibellÃ©s de notes

- Nouvelle candidature : `Envoi, <source>, par email` (libellÃ© court prÃ©fÃ©rÃ© d'Arnaud ; remplacement en masse possible via `Ctrl+H` dans Sheets â€” Ã‰dition â†’ Rechercher et remplacer).
- Relance : `; relance auto JJ/MM/AAAA (modÃ¨le X)`
- Sans email : `Email introuvable - a contacter par tÃ©lÃ©phone`
- Doublon d'envoi : une seule ligne + `(attention : email envoyÃ© deux fois le JJ/MM/AAAA)`

## â™»ï¸ Astuces validÃ©es

- **Restaurer un fichier supprimÃ©** : la corbeille Drive reste lisible par ID â†’ `copy_file` (avec `title` et `parent_id`) recrÃ©e une copie saine en un appel.
- **Un seul fichier fusion, vÃ©rifiÃ© avant livraison** : compter les lignes, contrÃ´ler l'en-tÃªte (pas de doublon d'en-tÃªte), relire la premiÃ¨re/derniÃ¨re ligne. Ne jamais livrer une fusion non relue.
- **Pas d'Ã©diteur de masse cÃ´tÃ© Drive** : pour un remplacement de texte en masse dans le suivi, la solution est `Ctrl+H` dans Google Sheets (Ã  indiquer Ã  Arnaud avec les chaÃ®nes exactes).

