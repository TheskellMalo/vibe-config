# 02 — Suivi Google Sheets (méthode « feuille fusion »)

## 📋 Structure de référence

En-tête (⚠️ la colonne « Numéro » contient un **espace final**) :  
`Entreprise | Lieu | Contact | Numéro  | État | Date de candidature | Notes`

- **État** (vocabulaire d'Arnaud) : `Envoyé`, `Pas envoyé`, `Aucun Recrutement`, `Réponse négative`, `Pas de réponse`, `Pas de service`, `Pas de contact`, `Échec envoi` (ajout validé par Arnaud le 09/11/2026 : envoi réel qui a rebondi — utilisé par la procédure 03 pour les bounces).
- **`Pas de service`** (sémantique arrêtée le 04/12/2026) : structure sans service en interne — **association, auto-entrepreneur ou très petite structure**. Attribué dès la liste (pas d'envoi, voir `01`) ou après une réponse qui révèle la nature de la structure (voir `03`).
- **Dates** : tout au format `JJ/MM/AAAA` sans heure (ex. `30/10/2026`), **y compris la colonne « Date de candidature »** — demandé par Arnaud le 02/11/2026 pour tous les fichiers de suivi. Les exports Drive (`2026-10-30 00:00:00`) sont convertis en `30/10/2026`.
- Les cellules vides apparaissent en `nan` dans l'export CSV Drive : les traiter comme vides, ne jamais écrire « nan ».
- L'ID de la feuille, les lignes protégées et les paires de correspondance sont définis dans `metiers/<métier>/PROFIL.md`.

## 🔌 Accès Drive : uniquement en direct

**Règle d'Arnaud (19/11/2026) : ne jamais passer par Zernio pour le Drive.** Tout accès Drive (recherche, lecture, copie, écriture) se fait via le connecteur direct `google_drive_mcp` ; tout envoi d'email via `gmail`. Ne pas tenter de lire, chercher ou écrire sur le Drive via Zernio, même pour gagner du temps.

## 🔒 Capacités réelles du connecteur Drive (vérifiées le 03/12/2026)

**`google_drive_mcp.update_file` fonctionne sur la feuille de suivi d'Arnaud** (découverte du 03/12/2026 : mise à jour directe réussie, 263 lignes modifiées en une passe). L'ancienne documentation « lecture seule, aucun update » est **périmée** : ne pas la recopier, ne pas bâtir de contournement sans avoir testé `update_file` d'abord.

- **Voie prioritaire** : `update_file` avec `text/csv` remplace tout le contenu de la feuille (une seule feuille, sans formules). Reconstruire le CSV fusionné en mémoire (étapes 1-2 ci-dessous), puis mettre à jour la feuille principale **directement**, sans fichier intermédiaire.
- **Toujours impossibles** : supprimer ou renommer un fichier Drive.
- Les fichiers supprimés restent **lisibles depuis la corbeille via leur ID**.

## 🧩 Méthode « feuille fusion » (solution de repli)

À utiliser uniquement si `update_file` échoue, ou si Arnaud préfère contrôler visuellement avant intégration. Elle crée un fichier Drive à nettoyer ensuite : anti-redondance, ne pas en empiler plusieurs.

1. Relire la feuille principale (`read_file_content`), parser le CSV (champs quotés, parser à états).
2. **Fusionner** : lignes existantes conservées + entreprises déjà suivies **mises à jour** (pas dupliquées) + nouvelles lignes ajoutées.
  - Correspondance par **nom normalisé** (minuscules, sans accents ni ponctuation) + paires explicites du PROFIL métier.
  - Ligne existante relancée : État → `Envoyé`, Contact complété si vide, Date dernière → `JJ/MM/AAAA`, note conservée + `; relance auto JJ/MM/AAAA (modèle X)`. **Garder la Date de candidature d'origine.** Ne jamais toucher aux lignes protégées listées dans le PROFIL.
3. Créer la feuille fusion : `create_file` avec `text_content` = CSV, `content_mime_type: 'text/csv'` (conversion auto en Google Sheet), titre `Liste des candidatures - fusion (JJ-MM-AAAA)`, dans le dossier Drive d'Arnaud (ID dans le PROFIL).
4. Arnaud copie-colle ensuite : `Ctrl+A`/`Ctrl+C` dans la fusion → tout sélectionner et vider la feuille principale → coller en A1 (`Ctrl+Shift+V` pour garder les mises en forme).

## 📝 Libellés de notes

- Nouvelle candidature : `Envoi, <source>, par email` (libellé court préféré d'Arnaud ; remplacement en masse possible via `Ctrl+H` dans Sheets — Édition → Rechercher et remplacer).
- Relance : `; relance auto JJ/MM/AAAA (modèle X)`
- Sans email : `Email introuvable - a contacter par téléphone`
- Doublon d'envoi : une seule ligne + `(attention : email envoyé deux fois le JJ/MM/AAAA)`

## ♻️ Astuces validées

- **Restaurer un fichier supprimé** : la corbeille Drive reste lisible par ID → `copy_file` (avec `title` et `parent_id`) recrée une copie saine en un appel.
- **Un seul fichier fusion, vérifié avant livraison** : compter les lignes, contrôler l'en-tête (pas de doublon d'en-tête), relire la première/dernière ligne. Ne jamais livrer une fusion non relue.
- **Pas d'éditeur de masse côté Drive** : pour un remplacement de texte en masse dans le suivi, la solution est `Ctrl+H` dans Google Sheets (à indiquer à Arnaud avec les chaînes exactes).
