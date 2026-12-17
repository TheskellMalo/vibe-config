---
name: candidature-automation
description: 'Charger ce skill pour toute campagne d''emails de candidature automatisée
  d''Arnaud, quel que soit le métier (actuellement TSSR / contrat de professionnalisation
  IT) : constitution de la liste d''entreprises (annuaire en ligne, site web, liste
  fournie), modèles d''emails validés, envoi par lots via Gmail, suivi Google Sheets,
  rapport de campagne et point de mise à jour. Ne pas modifier les modèles d''emails
  sans validation explicite d''Arnaud.'
metadata:
  source: ai-registry
  skill_id: 01a19c0c-4b7c-708c-970e-40113d8c398f
  version: '25'
---

# Candidature automatisation

Campagne d'emails de candidature, générique pour **tout métier**. La procédure commune (liste, envoi, suivi, mise à jour) est dans les fichiers numérotés à la racine ; chaque métier a son dossier `metiers/<métier>/` avec ses constantes, ses modèles validés et sa mémoire des campagnes.

## 👤 Sujet commun (tous métiers)

- **Arnaud MALLARD** — 06 42 84 00 21 — arnaud796100@gmail.com
- PJ normalisées : « CV - Arnaud MALLARD.pdf » et « Lettre de motivation - Arnaud MALLARD.pdf » (lettre adaptée au modèle).

## 🧭 Routage métier (avant toute campagne)

1. Identifier le métier demandé par Arnaud. **Défaut : `tssr`** si non précisé.
2. Lire `metiers/<métier>/PROFIL.md` → constantes du métier (formation, classification des modèles, IDs Drive, libellé Gmail des refus, spécificités du suivi).
3. Lire `metiers/<métier>/templates-emails.md` → modèles validés. **Ne jamais les reformuler** sans accord explicite d'Arnaud.

## ⚠️ Sécurité irréversible

1. Relire les modèles du métier avant tout envoi.
2. **Envoi réel = irréversible** : confirmation d'Arnaud requise avant de lancer un lot.
3. **Ne jamais inventer d'adresse email** : uniquement celles trouvées dans la source ou vérifiables. Si introuvable → statut « Pas envoyé ».
4. Ne jamais re-spammer une entreprise ayant déjà répondu négativement dans le suivi.
5. **Ne jamais modifier une lettre de motivation** (date, texte, mise en forme) : une modification automatique détruit sa syntaxe (gras, sauts de ligne…). Si la date figée n'est pas à jour, **ne rien lancer** et le signaler à Arnaud pour qu'il la mette à jour lui-même à la date du jour.

## 🏷️ Nature de la structure (règle du 04/12/2026)

**Association, auto-entrepreneur ou très petite structure sans service en interne** → État **« Pas de service »** du suivi (tag déjà listé).

- **Repéré dès la constitution de la liste** (fiche, statut juridique, description) → **pas d'envoi**, ligne directement taguée « Pas de service » (voir `01-liste-entreprises.md`).
- **Révélé dans l'email de réponse** (la structure se présente comme association, sans service interne, ou comme auto-entrepreneur) → requalifier la ligne à « Pas de service » (convention dans `03-mise-a-jour.md`).

## 📁 Structure

| Fichier | Contenu |
|---|---|
| `01-liste-entreprises.md` | Procédure : extraction d'une source, nature de la structure, choix de l'email, plan de campagne |
| `02-suivi-google-sheet.md` | Procédure : structure du suivi, mise à jour directe via `update_file` (voie prioritaire), méthode « feuille fusion » en solution de repli |
| `03-mise-a-jour.md` | Procédure : point post-campagne (bounces, refus, nouveaux emails, fusion MAJ) |
| `metiers/<métier>/PROFIL.md` | Constantes du métier : candidature, classification, IDs, campagne de référence |
| `metiers/<métier>/templates-emails.md` | Modèles d'emails validés du métier |
| `metiers/<métier>/entreprises-connues.md` | Mémoire des campagnes : emails vérifiés, pièges, domaines morts |

## 🔄 Workflow d'une campagne

1. **Métier + constantes** : routage ci-dessus → lire le PROFIL et les modèles du métier.
2. **Source** : confirmer la source de la liste (annuaire en ligne, site web, liste fournie par Arnaud).
3. **Liste** : suivre `01-liste-entreprises.md` → plan (nom, description, emails triés, email choisi, modèle). **Nature de la structure** : associations, auto-entrepreneurs et TPE sans service interne → État « Pas de service », **pas d'envoi**.
4. **Pièces jointes** : exporter depuis Drive le CV + la lettre adaptée au modèle. **Vérifier les dates figées dans les lettres** : si la date n'est pas à jour, **stopper la campagne et le dire à Arnaud** (il met la lettre à jour lui-même) — ne jamais modifier la lettre soi-même.
5. **Envoi** : par lots via `gmail`, 1 email par entreprise, PJ normalisées (ci-dessus). Journaliser chaque envoi (entreprise, email, statut).
6. **Suivi** : suivre `02-suivi-google-sheet.md` → feuille fusion complète (lignes existantes mises à jour + nouvelles lignes), jamais de fichier « ajouts » séparé.
7. **Rapport** : envoyer à Arnaud un email de bilan (envoyés/échecs/doublons, échecs détaillés avec piste de contact, recommandations).
8. **Point de mise à jour** (à la demande d'Arnaud, quelques jours après) : suivre `03-mise-a-jour.md`.

## ✅ Bonnes pratiques validées

- **Doublon d'envoi** : fusionner en une seule ligne + note « (attention : email envoyé deux fois le JJ/MM/AAAA) ».
- **Sans email public** : État « Pas envoyé », note « Email introuvable - a contacter par téléphone », chercher un contact nominatif.
- **Post-campagne** : recommander à Arnaud la relance téléphonique sous 7-10 jours, la surveillance du spam, le nettoyage des brouillons Gmail.
- **Campagne précédente** : ignorer les envois passés (re-cibler toute la liste) seulement si Arnaud le demande ; sinon, mettre à jour uniquement les lignes existantes.
- **Connecteurs (règle Arnaud du 19/11/2026)** : Drive et Gmail **uniquement via les connecteurs directs** (`google_drive_mcp` pour le Drive, `gmail` pour les envois). **Ne jamais passer par Zernio** pour accéder au Drive, ni pour tenter d'y lire ou d'y écrire quoi que ce soit.
- **Tableaux de bord HTML** (préférence Arnaud du 17/11/2026, valable pour toutes les futures générations HTML) : **aucun élément `<footer>`**, aucune trace de génération (HTML ou PDF, source, fusion MAJ, dates, refus intégrés) ; rien ne doit apparaître en bas de page. Livrer uniquement le fichier demandé, sans fichier dérivé ni explication superflue.
- **Messages de progression** (règle du 17/12/2026) : pendant les exécutions longues (constitution de liste, recensement, envoi par lots), **un seul message par jalon** (vague, étape majeure), jamais par micro-lot ; le rapport final ne re-résume pas les jalons déjà annoncés.

## 🪤 Pièges techniques Vibe (observés le 03/12/2026)

- **Limite mémoire `run_typescript` : ~16 Mo** (~12-15 appels outil par programme). Les PJ en base64 (CV ~167 Ko) comptent lourd : **lots de 10-12 envois maximum** par exécution.
- **Cache de rejeu des appels outil** : un appel aux arguments identiques à un appel déjà enregistré n'est **pas ré-exécuté**. Ne jamais re-soumettre le même envoi avec les mêmes arguments ; après un échec mémoire, un nouveau programme reprend **après** les index déjà partis.
- **PJ** : `download_file_content` sauvegarde dans `/home/user/tool-results/` (persistant pendant la conversation) ; lire en base64 via `tools.file_system.bash` (`base64 -w 0 <fichier>`), contrôler `was_truncated` et la longueur attendue.
- **Recherche Gmail indexée avec du retard** : ne pas conclure à un échec d'envoi sur une recherche faite dans la foulée.
- **Copie serveur → PC Arnaud** : un `cp` seul (sans chaînage) vers `/local-mount/`, qui déclenche une demande d'approbation ; sortie bash > 100 Ko sauvegardée dans `/home/user/tool-results/`.
- **Test précoce** (règle du 17/12/2026) : vérifier la capacité réelle d'un outil par un test direct avant de construire un contournement ; si le test contredit la documentation, corriger la documentation tout de suite.

## ➕ Ajouter un nouveau métier

Créer `metiers/<slug>/` sur le même gabarit que `metiers/tssr/` : `PROFIL.md` (constantes), `templates-emails.md` (à faire valider par Arnaud), `entreprises-connues.md` (vide au départ). **Réutiliser uniquement la procédure commune et le gabarit** — jamais les documents d'un autre métier (modèles d'emails, entreprises connues, IDs de suivi).
