# 01 â€” Constitution de la liste d'entreprises (toute source, tout mÃ©tier)

La campagne fonctionne Ã  partir de **n'importe quelle source** : annuaire en ligne, site d'une technopole/pÃ´le industriel, annuaires institutionnels (CCI, clusters, fÃ©dÃ©rationsâ€¦), rÃ©sultats de recherche, liste fournie par Arnaudâ€¦

## ðŸ—ºï¸ Ciblage gÃ©ographique (toujours avant l'extraction)

DÃ©finir la zone de recherche avec Arnaud via le **systÃ¨me de questions interactif** (`ask_user_question`), dans cet ordre strict :

1. **DÃ©partements & villes** (ex. Charente â€” AngoulÃªme ; Vienne â€” Poitiersâ€¦) ;
2. **RÃ©gion** (ex. Nouvelle-Aquitaine) ;
3. **Pays** (ex. France).

RÃ¨gles :

- Poser ces questions **en premier**, avant toute constitution de liste ; si Arnaud a dÃ©jÃ  prÃ©cisÃ© la zone dans sa demande, la confirmer en une seule question au lieu de la redemander.
- Les rÃ©ponses deviennent des **filtres de l'extraction** : ne retenir que les entreprises dont la fiche indique une localisation dans la zone ciblÃ©e ; exclure et signaler les entreprises hors zone.
- Ajouter la zone au plan de campagne (champ `zone` par entreprise) pour tracer chaque source.
- Si la source n'est pas filtrable gÃ©ographiquement, filtrer **Ã  la main aprÃ¨s extraction** sur la localisation des fiches.

## ðŸ•¸ï¸ Extraction depuis une source web

Les annuaires/sites d'entreprises ont des schÃ©mas rÃ©currents â€” toujours vÃ©rifier :

1. **Liste partielle en lazy-load / pagination** : l'ouverture de la page (open_url) ne retourne souvent qu'une partie des entreprises. Chercher la pagination, le bouton Â« load more Â» ou l'API JSON derriÃ¨re (wp-json, ajaxâ€¦).
2. **Emails rarement sur la page principale** : ils sont le plus souvent sur les **fiches individuelles**. ProcÃ©dure : rÃ©cupÃ©rer tous les noms + descriptions â†’ ouvrir chaque fiche â†’ extraire les emails.
3. **Filtres/secteurs** : les catÃ©gories du site servent Ã  la classification du modÃ¨le (rÃ¨gles dans `metiers/<mÃ©tier>/PROFIL.md`).
4. **VÃ©rifier l'exhaustivitÃ©** : compter les entreprises extraites vs le total annoncÃ© par le site ; signaler Ã  Arnaud toute lacune.
5. **Emails protÃ©gÃ©s** : emails obfusquÃ©s (Â« nom at domaine point com Â»), en image ou sur pages full-JS â†’ essayer la page /contact en HTML, les **mentions lÃ©gales / CGV** (l'Ã©diteur du site y figure souvent avec son email), puis une recherche `<nom> <ville> email contact`. En Ã©chec â†’ Â« Pas envoyÃ© Â» + piste (formulaire, tÃ©lÃ©phone, contact nominatif).
6. **DÃ©duplication** : la mÃªme entreprise peut apparaÃ®tre plusieurs fois (annuaire + site + recherche) â†’ fusionner par **nom normalisÃ©** (minuscules, sans accents ni ponctuation) ou domaine d'email identique ; garder la fiche la plus complÃ¨te et cumuler les emails trouvÃ©s.

## ðŸ·ï¸ Nature de la structure (avant l'envoi â€” rÃ¨gle du 04/12/2026)

Pour chaque entreprise, vÃ©rifier la nature de la structure sur la fiche (ou le site officiel, mentions lÃ©gales incluses) :

- **Association** : mentions Â« association Â», Â« loi 1901 Â», Â« fondation Â», Â« club Â», Â« comitÃ© Â», Â« amicale Â»â€¦
- **Auto-entrepreneur / entreprise individuelle** : statut Â« EI Â», Â« auto-entrepreneur Â», Â« micro-entreprise Â», fiche au nom du dirigeant, adresse de domicile, contact = le dirigeant lui-mÃªme.
- **TPE / structure sans service en interne** : effectif annoncÃ© trÃ¨s rÃ©duit, aucun service RH mentionnÃ©, contact gÃ©nÃ©rique unique.

ConsÃ©quences :

- Ces structures sont **exclues de l'envoi** : ligne du plan et du suivi directement Ã  l'Ã‰tat **Â« Pas de service Â»** (tag dÃ©jÃ  listÃ© dans le vocabulaire d'Arnaud).
- En cas de **doute** sur la nature â†’ demander Ã  Arnaud avant d'exclure ou d'envoyer.
- La rÃ©vÃ©lation peut aussi venir **d'une rÃ©ponse** aprÃ¨s envoi â†’ voir `03-mise-a-jour.md`.

## ðŸŽ¯ Choix de l'email (par ordre de prioritÃ©)

1. Email de **recrutement** : contient `jobs@`, `job@`, `recrutement@`, `rh@`, `career`, `talent`, `people`â€¦
2. Email **gÃ©nÃ©rique** : `contact@`, `info@`, `bonjour@`â€¦
3. Email nominatif trouvÃ© sur la fiche ou le site.
4. Aucun email public â†’ statut Â« Pas envoyÃ© Â», chercher un contact nominatif ou un formulaire de candidature.

## ðŸ“Œ Cas connus

Consulter `metiers/<mÃ©tier>/entreprises-connues.md` : emails vÃ©rifiÃ©s et piÃ¨ges des campagnes passÃ©es, Ã  rÃ©utiliser tels quels si ces entreprises reparaissent. **Alimenter ce fichier Ã  chaque nouvelle rencontre** (bounce, contact nominatif trouvÃ©, domaine mort, nature de la structure identifiÃ©eâ€¦).

## ðŸ“¦ Livrable : le plan de campagne

Construire un plan (JSON local) avec, pour chaque entreprise :
`nom`, `description`, `emails` (triÃ©s par prioritÃ©), `email_choisi`, `modele` (selon les modÃ¨les du mÃ©tier), `nature` (association / auto-entrepreneur / TPE / entreprise), `etat` (Â« Pas de service Â» dÃ¨s la constitution pour les structures exclues, sinon vide jusqu'Ã  l'envoi), `source`, `zone`.
Enregistrer le plan et le journal des envois localement (ex. `/home/user/campaign/`) pour pouvoir gÃ©nÃ©rer le suivi et le rapport.
