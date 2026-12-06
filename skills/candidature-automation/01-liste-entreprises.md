# 01 — Constitution de la liste d'entreprises (toute source, tout métier)

La campagne fonctionne à partir de **n'importe quelle source** : annuaire en ligne, site d'une technopole/pôle industriel, annuaires institutionnels (CCI, clusters, fédérations…), résultats de recherche, liste fournie par Arnaud…

## 🗺️ Ciblage géographique (toujours avant l'extraction)

Définir la zone de recherche avec Arnaud via le **système de questions interactif** (`ask_user_question`), dans cet ordre strict :

1. **Départements & villes** (ex. Charente — Angoulême ; Vienne — Poitiers…) ;
2. **Région** (ex. Nouvelle-Aquitaine) ;
3. **Pays** (ex. France).

Règles :

- Poser ces questions **en premier**, avant toute constitution de liste ; si Arnaud a déjà précisé la zone dans sa demande, la confirmer en une seule question au lieu de la redemander.
- Les réponses deviennent des **filtres de l'extraction** : ne retenir que les entreprises dont la fiche indique une localisation dans la zone ciblée ; exclure et signaler les entreprises hors zone.
- Ajouter la zone au plan de campagne (champ `zone` par entreprise) pour tracer chaque source.
- Si la source n'est pas filtrable géographiquement, filtrer **à la main après extraction** sur la localisation des fiches.

## 🕸️ Extraction depuis une source web

Les annuaires/sites d'entreprises ont des schémas récurrents — toujours vérifier :

1. **Liste partielle en lazy-load / pagination** : l'ouverture de la page (open_url) ne retourne souvent qu'une partie des entreprises. Chercher la pagination, le bouton « load more » ou l'API JSON derrière (wp-json, ajax…).
2. **Emails rarement sur la page principale** : ils sont le plus souvent sur les **fiches individuelles**. Procédure : récupérer tous les noms + descriptions → ouvrir chaque fiche → extraire les emails.
3. **Filtres/secteurs** : les catégories du site servent à la classification du modèle (règles dans `metiers/<métier>/PROFIL.md`).
4. **Vérifier l'exhaustivité** : compter les entreprises extraites vs le total annoncé par le site ; signaler à Arnaud toute lacune.
5. **Emails protégés** : emails obfusqués (« nom at domaine point com »), en image ou sur pages full-JS → essayer la page /contact en HTML, les **mentions légales / CGV** (l'éditeur du site y figure souvent avec son email), puis une recherche `<nom> <ville> email contact`. En échec → « Pas envoyé » + piste (formulaire, téléphone, contact nominatif).
6. **Déduplication** : la même entreprise peut apparaître plusieurs fois (annuaire + site + recherche) → fusionner par **nom normalisé** (minuscules, sans accents ni ponctuation) ou domaine d'email identique ; garder la fiche la plus complète et cumuler les emails trouvés.

## 🏷️ Nature de la structure (avant l'envoi — règle du 04/12/2026)

Pour chaque entreprise, vérifier la nature de la structure sur la fiche (ou le site officiel, mentions légales incluses) :

- **Association** : mentions « association », « loi 1901 », « fondation », « club », « comité », « amicale »…
- **Auto-entrepreneur / entreprise individuelle** : statut « EI », « auto-entrepreneur », « micro-entreprise », fiche au nom du dirigeant, adresse de domicile, contact = le dirigeant lui-même.
- **TPE / structure sans service en interne** : effectif annoncé très réduit, aucun service RH mentionné, contact générique unique.

Conséquences :

- Ces structures sont **exclues de l'envoi** : ligne du plan et du suivi directement à l'État **« Pas de service »** (tag déjà listé dans le vocabulaire d'Arnaud).
- En cas de **doute** sur la nature → demander à Arnaud avant d'exclure ou d'envoyer.
- La révélation peut aussi venir **d'une réponse** après envoi → voir `03-mise-a-jour.md`.

## 🎯 Choix de l'email (par ordre de priorité)

1. Email de **recrutement** : contient `jobs@`, `job@`, `recrutement@`, `rh@`, `career`, `talent`, `people`…
2. Email **générique** : `contact@`, `info@`, `bonjour@`…
3. Email nominatif trouvé sur la fiche ou le site.
4. Aucun email public → statut « Pas envoyé », chercher un contact nominatif ou un formulaire de candidature.

## 📌 Cas connus

Consulter `metiers/<métier>/entreprises-connues.md` : emails vérifiés et pièges des campagnes passées, à réutiliser tels quels si ces entreprises reparaissent. **Alimenter ce fichier à chaque nouvelle rencontre** (bounce, contact nominatif trouvé, domaine mort, nature de la structure identifiée…).

## 📦 Livrable : le plan de campagne

Construire un plan (JSON local) avec, pour chaque entreprise :
`nom`, `description`, `emails` (triés par priorité), `email_choisi`, `modele` (selon les modèles du métier), `nature` (association / auto-entrepreneur / TPE / entreprise), `etat` (« Pas de service » dès la constitution pour les structures exclues, sinon vide jusqu'à l'envoi), `source`, `zone`.
Enregistrer le plan et le journal des envois localement (ex. `/home/user/campaign/`) pour pouvoir générer le suivi et le rapport.
