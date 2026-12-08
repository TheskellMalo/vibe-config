---
name: candidature-automation
description: 'Charger ce skill pour toute campagne d''emails de candidature automatisÃ©e
  d''Arnaud, quel que soit le mÃ©tier (actuellement TSSR / contrat de professionnalisation
  IT) : constitution de la liste d''entreprises (annuaire en ligne, site web, liste
  fournie), modÃ¨les d''emails validÃ©s, envoi par lots via Gmail, suivi Google Sheets,
  rapport de campagne et point de mise Ã  jour. Ne pas modifier les modÃ¨les d''emails
  sans validation explicite d''Arnaud.'
metadata:
  source: ai-registry
  skill_id: 01a19c0c-4b7c-708c-970e-40113d8c398f
  version: '25'
---

# Candidature automatisation

Campagne d'emails de candidature, gÃ©nÃ©rique pour **tout mÃ©tier**. La procÃ©dure commune (liste, envoi, suivi, mise Ã  jour) est dans les fichiers numÃ©rotÃ©s Ã  la racine ; chaque mÃ©tier a son dossier `metiers/<mÃ©tier>/` avec ses constantes, ses modÃ¨les validÃ©s et sa mÃ©moire des campagnes.

## ðŸ‘¤ Sujet commun (tous mÃ©tiers)

- **Arnaud MALLARD** â€” 06 42 84 00 21 â€” arnaud796100@gmail.com
- PJ normalisÃ©es : Â« CV - Arnaud MALLARD.pdf Â» et Â« Lettre de motivation - Arnaud MALLARD.pdf Â» (lettre adaptÃ©e au modÃ¨le).

## ðŸ§­ Routage mÃ©tier (avant toute campagne)

1. Identifier le mÃ©tier demandÃ© par Arnaud. **DÃ©faut : `tssr`** si non prÃ©cisÃ©.
2. Lire `metiers/<mÃ©tier>/PROFIL.md` â†’ constantes du mÃ©tier (formation, classification des modÃ¨les, IDs Drive, libellÃ© Gmail des refus, spÃ©cificitÃ©s du suivi).
3. Lire `metiers/<mÃ©tier>/templates-emails.md` â†’ modÃ¨les validÃ©s. **Ne jamais les reformuler** sans accord explicite d'Arnaud.

## âš ï¸ SÃ©curitÃ© irrÃ©versible

1. Relire les modÃ¨les du mÃ©tier avant tout envoi.
2. **Envoi rÃ©el = irrÃ©versible** : confirmation d'Arnaud requise avant de lancer un lot.
3. **Ne jamais inventer d'adresse email** : uniquement celles trouvÃ©es dans la source ou vÃ©rifiables. Si introuvable â†’ statut Â« Pas envoyÃ© Â».
4. Ne jamais re-spammer une entreprise ayant dÃ©jÃ  rÃ©pondu nÃ©gativement dans le suivi.
5. **Ne jamais modifier une lettre de motivation** (date, texte, mise en forme) : une modification automatique dÃ©truit sa syntaxe (gras, sauts de ligneâ€¦). Si la date figÃ©e n'est pas Ã  jour, **ne rien lancer** et le signaler Ã  Arnaud pour qu'il la mette Ã  jour lui-mÃªme Ã  la date du jour.

## ðŸ·ï¸ Nature de la structure (rÃ¨gle du 04/12/2026)

**Association, auto-entrepreneur ou trÃ¨s petite structure sans service en interne** â†’ Ã‰tat **Â« Pas de service Â»** du suivi (tag dÃ©jÃ  listÃ©).

- **RepÃ©rÃ© dÃ¨s la constitution de la liste** (fiche, statut juridique, description) â†’ **pas d'envoi**, ligne directement taguÃ©e Â« Pas de service Â» (voir `01-liste-entreprises.md`).
- **RÃ©vÃ©lÃ© dans l'email de rÃ©ponse** (la structure se prÃ©sente comme association, sans service interne, ou comme auto-entrepreneur) â†’ requalifier la ligne Ã  Â« Pas de service Â» (convention dans `03-mise-a-jour.md`).

## ðŸ“ Structure

| Fichier | Contenu |
|---|---|
| `01-liste-entreprises.md` | ProcÃ©dure : extraction d'une source, nature de la structure, choix de l'email, plan de campagne |
| `02-suivi-google-sheet.md` | ProcÃ©dure : structure du suivi, mÃ©thode Â« feuille fusion Â», limitation Drive |
| `03-mise-a-jour.md` | ProcÃ©dure : point post-campagne (bounces, refus, nouveaux emails, fusion MAJ) |
| `metiers/<mÃ©tier>/PROFIL.md` | Constantes du mÃ©tier : candidature, classification, IDs, campagne de rÃ©fÃ©rence |
| `metiers/<mÃ©tier>/templates-emails.md` | ModÃ¨les d'emails validÃ©s du mÃ©tier |
| `metiers/<mÃ©tier>/entreprises-connues.md` | MÃ©moire des campagnes : emails vÃ©rifiÃ©s, piÃ¨ges, domaines morts |

## ðŸ”„ Workflow d'une campagne

1. **MÃ©tier + constantes** : routage ci-dessus â†’ lire le PROFIL et les modÃ¨les du mÃ©tier.
2. **Source** : confirmer la source de la liste (annuaire en ligne, site web, liste fournie par Arnaud).
3. **Liste** : suivre `01-liste-entreprises.md` â†’ plan (nom, description, emails triÃ©s, email choisi, modÃ¨le). **Nature de la structure** : associations, auto-entrepreneurs et TPE sans service interne â†’ Ã‰tat Â« Pas de service Â», **pas d'envoi**.
4. **PiÃ¨ces jointes** : exporter depuis Drive le CV + la lettre adaptÃ©e au modÃ¨le. **VÃ©rifier les dates figÃ©es dans les lettres** : si la date n'est pas Ã  jour, **stopper la campagne et le dire Ã  Arnaud** (il met la lettre Ã  jour lui-mÃªme) â€” ne jamais modifier la lettre soi-mÃªme.
5. **Envoi** : par lots via `gmail`, 1 email par entreprise, PJ normalisÃ©es (ci-dessus). Journaliser chaque envoi (entreprise, email, statut).
6. **Suivi** : suivre `02-suivi-google-sheet.md` â†’ feuille fusion complÃ¨te (lignes existantes mises Ã  jour + nouvelles lignes), jamais de fichier Â« ajouts Â» sÃ©parÃ©.
7. **Rapport** : envoyer Ã  Arnaud un email de bilan (envoyÃ©s/Ã©checs/doublons, Ã©checs dÃ©taillÃ©s avec piste de contact, recommandations).
8. **Point de mise Ã  jour** (Ã  la demande d'Arnaud, quelques jours aprÃ¨s) : suivre `03-mise-a-jour.md`.

## âœ… Bonnes pratiques validÃ©es

- **Doublon d'envoi** : fusionner en une seule ligne + note Â« (attention : email envoyÃ© deux fois le JJ/MM/AAAA) Â».
- **Sans email public** : Ã‰tat Â« Pas envoyÃ© Â», note Â« Email introuvable - a contacter par tÃ©lÃ©phone Â», chercher un contact nominatif.
- **Post-campagne** : recommander Ã  Arnaud la relance tÃ©lÃ©phonique sous 7-10 jours, la surveillance du spam, le nettoyage des brouillons Gmail.
- **Campagne prÃ©cÃ©dente** : ignorer les envois passÃ©s (re-cibler toute la liste) seulement si Arnaud le demande ; sinon, mettre Ã  jour uniquement les lignes existantes.
- **Connecteurs (rÃ¨gle Arnaud du 19/11/2026)** : Drive et Gmail **uniquement via les connecteurs directs** (`google_drive_mcp` pour le Drive, `gmail` pour les envois). **Ne jamais passer par Zernio** pour accÃ©der au Drive, ni pour tenter d'y lire ou d'y Ã©crire quoi que ce soit.
- **Tableaux de bord HTML** (prÃ©fÃ©rence Arnaud du 17/11/2026, valable pour toutes les futures gÃ©nÃ©rations HTML) : **aucun Ã©lÃ©ment `<footer>`**, aucune trace de gÃ©nÃ©ration (HTML ou PDF, source, fusion MAJ, dates, refus intÃ©grÃ©s) ; rien ne doit apparaÃ®tre en bas de page. Livrer uniquement le fichier demandÃ©, sans fichier dÃ©rivÃ© ni explication superflue.

## âž• Ajouter un nouveau mÃ©tier

CrÃ©er `metiers/<slug>/` sur le mÃªme gabarit que `metiers/tssr/` : `PROFIL.md` (constantes), `templates-emails.md` (Ã  faire valider par Arnaud), `entreprises-connues.md` (vide au dÃ©part). **RÃ©utiliser uniquement la procÃ©dure commune et le gabarit** â€” jamais les documents d'un autre mÃ©tier (modÃ¨les d'emails, entreprises connues, IDs de suivi).
