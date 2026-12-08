# 03 â€” Mise Ã  jour des candidatures (point post-campagne, tout mÃ©tier)

DÃ©clencheur : Arnaud demande Â« un point sur les candidatures Â» ou une mise Ã  jour du suivi.

## ðŸ”„ Ordre Ã  respecter

1. **Bounces** (emails non aboutis) â†’ 2. **Refus** (libellÃ© Gmail) â†’ 3. **Nouveaux emails** â†’ 4. **Fusion MAJ** â†’ 5. **Livraison + rÃ©cap**.

## 1ï¸âƒ£ DÃ©tecter les envois qui n'ont pas abouti

- Gmail : `search_threads` avec `in:anywhere from:mailer-daemon newer_than:Xj` **et** `in:anywhere from:postmaster newer_than:Xj`.
- Extraire les adresses Ã©chouÃ©es des snippets (regex sur Â« Ã  <email> Â» / Â« to <email> Â»). Pour les corps complets (ex. bounce Gandi Â« Undelivered Mail Returned to Sender Â»), faire `get_thread` et lire le message du daemon, pas celui d'Arnaud.
- **Quatre types d'Ã©chec Ã  distinguer** (le message du daemon le dit) :
  - Â« Adresse introuvable Â» â†’ boÃ®te morte â†’ chercher un nouvel email ;
  - Â« Domaine introuvable Â» â†’ site/boÃ®te morts â†’ chercher un nouvel email ;
  - Â« Message bloquÃ© Â» â†’ **anti-spam, l'adresse existe** â†’ noter Â« rÃ©essayer ou tÃ©lÃ©phone Â», pas de nouvel email Ã  chercher ;
  - Â« Groupe fermÃ© Â» (Google Groups/Workspace : Â« the group â€¦ may not exist / only accepts messages from people in its organization Â») â†’ **l'adresse existe mais refuse les expÃ©diteurs externes** â†’ passer par le site/formulaire, ne pas rÃ©essayer ni chercher un nouvel email (cas Kocliko, Maltem â€” 09/11/2026).
- **Rejet â‰  adresse morte** : un 550 Â« Recipient address rejected Â» alors que l'adresse est **toujours affichÃ©e sur le site officiel** (cas Soors jobs@soors.fr, Truemark â€” 09/11/2026) â†’ noter Â« rÃ©essayer Â», ne pas chercher un nouvel email (le site fait foi).
- **PiÃ¨ge validÃ©** : l'adresse d'envoi peut exister et relayer vers une boÃ®te finale morte. Toujours croiser le thread Gmail : message envoyÃ© + bounce dans le mÃªme thread = Ã©chec, mÃªme si l'Ã©tat Ã©tait Â« EnvoyÃ© Â».
- Associer chaque adresse Ã©chouÃ©e Ã  son entreprise via la colonne Contact de la fusion (matching exact sur l'email). Si introuvable : chercher le nom par proximitÃ© (ex. via le domaine de l'adresse).

## 2ï¸âƒ£ RepÃ©rer les refus

- LibellÃ© Gmail des refus : **dÃ©fini dans `metiers/<mÃ©tier>/PROFIL.md`**. Rechercher par `label:<nom>` ; si 0 rÃ©sultat, rÃ©essayer avec l'ID et `in:anywhere`.
- Filtrer les messages d'Arnaud (ses propres envois sont dans les mÃªmes threads) ; ne garder que les rÃ©ponses des entreprises.
- Mapper l'expÃ©diteur â†’ entreprise via la colonne Contact. Certains refus concernent d'anciennes candidatures hors campagne : vÃ©rifier si l'Ã‰tat de la ligne doit Ãªtre requalifiÃ© (ex. Â« Pas de rÃ©ponse Â» â†’ Â« RÃ©ponse nÃ©gative Â»).
- **RÃ©ponses qui rÃ©vÃ¨lent la nature de la structure** (rÃ¨gle du 04/12/2026) : l'email prÃ©sent la structure comme une **association**, une structure **sans service en interne** ou un **auto-entrepreneur** â†’ ce n'est pas un refus : requalifier la ligne Ã  l'Ã‰tat **`Pas de service`** (convention ci-dessous, section 4).

## 3ï¸âƒ£ Chercher les nouveaux emails

- Une recherche web par entreprise (`<nom> <ville> email contact`), puis **ouvrir les pages prometteuses** (site officiel, /contact, annuaires pro) et extraire les emails.
- Sources jugÃ©es fiables : le site officiel de l'entreprise, les annuaires pro (ex. ALEOU, AFCA). En Ã©chec : sites full-JS, Facebook, societe.com (emails masquÃ©s).
- **Jamais inventer ni corriger au hasard** : une coquille Ã©vidente (ex. `gmail.fr`â†’`gmail.com`) doit Ãªtre confirmÃ©e par une source avant utilisation.
- Ceux qu'on ne trouve pas â†’ liste explicite Â« recherche manuelle Â» pour Arnaud, avec la meilleure piste (formulaire, tÃ©lÃ©phone, Facebook, contact nominatif).

## 4ï¸âƒ£ Construire la fusion MAJ

Lire la fusion la plus rÃ©cente (ou la feuille principale si Arnaud y a collÃ©), appliquer les updates, puis `create_file` (CSV â†’ Google Sheet) dans le dossier Drive d'Arnaud.

**Conventions de mise Ã  jour :**

| Cas | Ã‰tat | Contact | Notes |
|---|---|---|---|
| Refus reÃ§u | `RÃ©ponse nÃ©gative` | inchangÃ© | `Refus reÃ§u par email le JJ/MM/AAAA ; envoi, <source>, par email` |
| RÃ©ponse rÃ©vÃ©lant une association, un auto-entrepreneur ou une structure sans service interne (04/12/2026) | `Pas de service` | inchangÃ© | `<nature rÃ©vÃ©lÃ©e> - pas de service en interne (rÃ©ponse du JJ/MM/AAAA)` |
| Refus via plateforme (Indeed/Recruitee) | `RÃ©ponse nÃ©gative` | inchangÃ© | `Refus via <plateforme> (mois AAAA)` |
| Bounce + nouvel email trouvÃ© | `Ã‰chec envoi` | **nouvel email** | `Email rebondi ; nouvel email <X> - Ã  renvoyer` |
| Bounce sans email trouvÃ© | `Ã‰chec envoi` | inchangÃ© | `Email rebondi ; pas d'email public - <piste (formulaire/tÃ©lÃ©phone/Facebook)>` |
| Bounce anti-spam | `Ã‰chec envoi` | inchangÃ© | `Message bloquÃ© par le serveur destinataire (anti-spam) - rÃ©essayer ou tÃ©lÃ©phone` |
| Bounce groupe fermÃ© (Google Groups/Workspace) | `Ã‰chec envoi` | inchangÃ© | `Groupe Google fermÃ© aux expÃ©diteurs externes - passer par le site ou le formulaire` |
| Bounce Â« rejetÃ©e mais toujours affichÃ©e sur le site officiel Â» | `Ã‰chec envoi` | inchangÃ© | `adresse rejetÃ©e (550) mais toujours officielle - rÃ©essayer` |
| Bounce/Ã©chec avec formulaire en ligne trouvÃ© | `Ã‰chec envoi` | **lien du formulaire** (Ã  la place de l'email) | note avec la cause du rebond + piste â€” convention Arnaud du 02/11/2026 |
| Email retrouvÃ© aprÃ¨s un premier Ã©chec de recherche | `Pas envoyÃ©` | nouvel email | `Email trouvÃ© : <X> - Ã  envoyer` |
| Relance Ã©chouÃ©e (ligne dÃ©jÃ  existante) | inchangÃ© (l'envoi d'origine a abouti) | inchangÃ© | conserver la note + `relance auto JJ/MM/AAAA Ã©chouÃ©e (<adresse> invalide) - rÃ©essayer via <bonne adresse>` |

- Date derniÃ¨re candidature â†’ JJ/MM/AAAA pour les refus.
- Si la note standard change (ex. Â« Envoi, <source>, par email Â»), l'appliquer Ã  toutes les lignes non concernÃ©es par les updates.

## 5ï¸âƒ£ Livraison

- **VÃ©rifier avant de livrer** : relire le fichier crÃ©Ã© (compter les lignes, spot-check une ligne de chaque type â€” refus, Ã©chec avec nouvel email, ligne ordinaire). Ne jamais livrer une fusion non relue.
- RÃ©cap pour Arnaud : tableau des nouveaux emails trouvÃ©s (avec sources), liste Â« recherche manuelle Â» avec pistes, liste des refus, nombre de lignes modifiÃ©es, fichiers obsolÃ¨tes Ã  supprimer (toute fusion prÃ©cÃ©dente remplacÃ©e par la nouvelle).
