# 03 — Mise à jour des candidatures (point post-campagne, tout métier)

Déclencheur : Arnaud demande « un point sur les candidatures » ou une mise à jour du suivi.

## 🔄 Ordre à respecter

1. **Bounces** (emails non aboutis) → 2. **Refus** (libellé Gmail) → 3. **Nouveaux emails** → 4. **Fusion MAJ** → 5. **Livraison + récap**.

## 1️⃣ Détecter les envois qui n'ont pas abouti

- Gmail : `search_threads` avec `in:anywhere from:mailer-daemon newer_than:Xj` **et** `in:anywhere from:postmaster newer_than:Xj`.
- Extraire les adresses échouées des snippets (regex sur « à <email> » / « to <email> »). Pour les corps complets (ex. bounce Gandi « Undelivered Mail Returned to Sender »), faire `get_thread` et lire le message du daemon, pas celui d'Arnaud.
- **Quatre types d'échec à distinguer** (le message du daemon le dit) :
  - « Adresse introuvable » → boîte morte → chercher un nouvel email ;
  - « Domaine introuvable » → site/boîte morts → chercher un nouvel email ;
  - « Message bloqué » → **anti-spam, l'adresse existe** → noter « réessayer ou téléphone », pas de nouvel email à chercher ;
  - « Groupe fermé » (Google Groups/Workspace : « the group … may not exist / only accepts messages from people in its organization ») → **l'adresse existe mais refuse les expéditeurs externes** → passer par le site/formulaire, ne pas réessayer ni chercher un nouvel email (cas Kocliko, Maltem — 09/11/2026).
- **Rejet ≠ adresse morte** : un 550 « Recipient address rejected » alors que l'adresse est **toujours affichée sur le site officiel** (cas Soors jobs@soors.fr, Truemark — 09/11/2026) → noter « réessayer », ne pas chercher un nouvel email (le site fait foi).
- **Piège validé** : l'adresse d'envoi peut exister et relayer vers une boîte finale morte. Toujours croiser le thread Gmail : message envoyé + bounce dans le même thread = échec, même si l'état était « Envoyé ».
- Associer chaque adresse échouée à son entreprise via la colonne Contact de la fusion (matching exact sur l'email). Si introuvable : chercher le nom par proximité (ex. via le domaine de l'adresse).

## 2️⃣ Repérer les refus

- Libellé Gmail des refus : **défini dans `metiers/<métier>/PROFIL.md`**. Rechercher par `label:<nom>` ; si 0 résultat, réessayer avec l'ID et `in:anywhere`.
- Filtrer les messages d'Arnaud (ses propres envois sont dans les mêmes threads) ; ne garder que les réponses des entreprises.
- Mapper l'expéditeur → entreprise via la colonne Contact. Certains refus concernent d'anciennes candidatures hors campagne : vérifier si l'État de la ligne doit être requalifié (ex. « Pas de réponse » → « Réponse négative »).
- **Réponses qui révèlent la nature de la structure** (règle du 04/12/2026) : l'email présente la structure comme une **association**, une structure **sans service en interne** ou un **auto-entrepreneur** → ce n'est pas un refus : requalifier la ligne à l'État **`Pas de service`** (convention ci-dessous, section 4).

## 3️⃣ Chercher les nouveaux emails

- Une recherche web par entreprise (`<nom> <ville> email contact`), puis **ouvrir les pages prometteuses** (site officiel, /contact, annuaires pro) et extraire les emails.
- Sources jugées fiables : le site officiel de l'entreprise, les annuaires pro (ex. ALEOU, AFCA). En échec : sites full-JS, Facebook, societe.com (emails masqués).
- **Jamais inventer ni corriger au hasard** : une coquille évidente (ex. `gmail.fr`→`gmail.com`) doit être confirmée par une source avant utilisation.
- Ceux qu'on ne trouve pas → liste explicite « recherche manuelle » pour Arnaud, avec la meilleure piste (formulaire, téléphone, Facebook, contact nominatif).

## 4️⃣ Construire la fusion MAJ

Lire la fusion la plus récente (ou la feuille principale si Arnaud y a collé), appliquer les updates, puis `create_file` (CSV → Google Sheet) dans le dossier Drive d'Arnaud.

**Conventions de mise à jour :**

| Cas | État | Contact | Notes |
|---|---|---|---|
| Refus reçu | `Réponse négative` | inchangé | `Refus reçu par email le JJ/MM/AAAA ; envoi, <source>, par email` |
| Réponse révélant une association, un auto-entrepreneur ou une structure sans service interne (04/12/2026) | `Pas de service` | inchangé | `<nature révélée> - pas de service en interne (réponse du JJ/MM/AAAA)` |
| Refus via plateforme (Indeed/Recruitee) | `Réponse négative` | inchangé | `Refus via <plateforme> (mois AAAA)` |
| Bounce + nouvel email trouvé | `Échec envoi` | **nouvel email** | `Email rebondi ; nouvel email <X> - à renvoyer` |
| Bounce sans email trouvé | `Échec envoi` | inchangé | `Email rebondi ; pas d'email public - <piste (formulaire/téléphone/Facebook)>` |
| Bounce anti-spam | `Échec envoi` | inchangé | `Message bloqué par le serveur destinataire (anti-spam) - réessayer ou téléphone` |
| Bounce groupe fermé (Google Groups/Workspace) | `Échec envoi` | inchangé | `Groupe Google fermé aux expéditeurs externes - passer par le site ou le formulaire` |
| Bounce « rejetée mais toujours affichée sur le site officiel » | `Échec envoi` | inchangé | `adresse rejetée (550) mais toujours officielle - réessayer` |
| Bounce/échec avec formulaire en ligne trouvé | `Échec envoi` | **lien du formulaire** (à la place de l'email) | note avec la cause du rebond + piste — convention Arnaud du 02/11/2026 |
| Email retrouvé après un premier échec de recherche | `Pas envoyé` | nouvel email | `Email trouvé : <X> - à envoyer` |
| Relance échouée (ligne déjà existante) | inchangé (l'envoi d'origine a abouti) | inchangé | conserver la note + `relance auto JJ/MM/AAAA échouée (<adresse> invalide) - réessayer via <bonne adresse>` |

- Date dernière candidature → JJ/MM/AAAA pour les refus.
- Si la note standard change (ex. « Envoi, <source>, par email »), l'appliquer à toutes les lignes non concernées par les updates.

## 5️⃣ Livraison

- **Vérifier avant de livrer** : relire le fichier créé (compter les lignes, spot-check une ligne de chaque type — refus, échec avec nouvel email, ligne ordinaire). Ne jamais livrer une fusion non relue.
- Récap pour Arnaud : tableau des nouveaux emails trouvés (avec sources), liste « recherche manuelle » avec pistes, liste des refus, nombre de lignes modifiées, fichiers obsolètes à supprimer (toute fusion précédente remplacée par la nouvelle).
