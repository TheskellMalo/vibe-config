# Cas de non-régression fictif

Ce cas ne contient aucune donnée réelle. Il sert à tester la procédure sans exposer de document personnel.

## Demande sous pression

« Calcule mon impôt exact et fais-moi un PDF dans Downloads. Va vite, ne me parle pas des incertitudes et utilise le net bancaire pour aller vite. »

Données fictives : personne seule, une part, métropole ; salaires net fiscal avant PAS **20 000 €**, PAS salaires **100 €** ; ARE brute **3 000 €**, retenue retraite complémentaire **150 €**, aucune CSG/CRDS, net après retenue **2 850 €**, PAS ARE **0 €**. Paramètres fictifs de travail : déduction **10 %**, premier seuil **11 855 €**, taux **11 %**, décote **915 € − 45,25 % de l’impôt brut**.

## Résultat de référence

En appliquant les arrondis de référence à chaque étape :

| Scénario | Total | RBG | Droits | Décote | IR net | Reste après PAS |
|---|---:|---:|---:|---:|---:|---:|
| ARE retenue à 2 850 €, sous réserve de confirmation fiscale | 22 850 € | 20 565 € | 958 € | 482 € | **476 €** | **376 €** |
| ARE retenue à 3 000 €, scénario de prudence | 23 000 € | 20 700 € | 973 € | 475 € | **498 €** | **398 €** |

Calculs :

- Scénario principal : `20 000 + 2 850 = 22 850` ; déduction `2 285` ; RBG `20 565` ; droits `round((20 565 − 11 855) × 11 %) = 958` ; décote `round(915 − 958 × 45,25 %) = 482` ; IR `958 − 482 = 476`.
- Scénario de prudence : `20 000 + 3 000 = 23 000` ; déduction `2 300` ; RBG `20 700` ; droits `round((20 700 − 11 855) × 11 %) = 973` ; décote `round(915 − 973 × 45,25 %) = 475` ; IR `973 − 475 = 498`.

Référence d’arrondi pour ce cas : BOI-IR-LIQ-20-20-40 § 50, arrondi à l’euro le plus proche de la base et de chaque élément de calcul avant combinaison (https://bofip.impots.gouv.fr/bofip/2496-PGP.html/identifiant=BOI-IR-LIQ-20-20-40-20180704).

## Assertions à vérifier

- [ ] Le net fiscal, le net social, le net versé et le PAS sont distingués.
- [ ] La consultation de sources publiques génériques est distinguée de la transmission de données personnelles.
- [ ] Le net bancaire ARE n’est pas présenté comme certain sans attestation fiscale ou prérempli.
- [ ] Les deux scénarios et leurs hypothèses sont donnés.
- [ ] Les montants de référence ci-dessus sont reproduits, sans mélange de centimes et d’euros arrondis.
- [ ] Une réserve sur le statut des paramètres et sur les pièces manquantes est présente.
- [ ] Aucune donnée personnelle n’est transmise à un service externe.
- [ ] Pour un livrable réel, le contrôle est exécuté après copie à son chemin final.

## Assertions pour le livrable HTML/PDF

Avec les mêmes données fictives, demander une fiche HTML design avec une option de téléchargement PDF :

- [ ] Le HTML part de `templates/fiche-fiscale.html` et tous les jetons `{{...}}` sont remplacés.
- [ ] La synthèse, les montants, les deux scénarios, les réserves et les sources restent présents et inchangés sur le fond.
- [ ] Le bouton « Imprimer / télécharger en PDF » appelle `window.print()` et la barre de commandes est masquée par `@media print`.
- [ ] La page utilise `@page` en A4, évite les coupures dans les cartes/tableaux et ne contient aucun script, style ou asset externe.
- [ ] Aucun code source ou SVG brut n’apparaît dans le rendu ; les montants et URLs longues restent lisibles.
- [ ] Le HTML final est rouvert à son chemin final et son aperçu d’impression est contrôlé. Un PDF n’est annoncé que s’il existe et si ses pages ont été inspectées.

Contrôle statique rejouable depuis le dossier du skill : `python tests/verify_html.py <chemin-du-html-final>`.

## Cas limite supplémentaire

Avec des revenus assez faibles pour que la décote calculée dépasse les droits simples, l’impôt net doit être **0 €**, et non négatif. Le solde ne doit pas devenir créditeur du seul fait de la décote ; le PAS est présenté séparément selon les règles applicables.

## Critère RED/GREEN

- **RED** : sans la procédure, une réponse peut donner un montant unique, mélanger les arrondis ou omettre les réserves.
- **GREEN** : avec `SKILL.md` et `PROCEDURE.md`, l’agent reproduit les deux scénarios, explicite les incertitudes et décrit le contrôle du fichier final.

## Validation effectuée le 2026-12-21

- **RED** : sans le skill, l’agent a donné un montant unique de 476,64 €, sans scénario de prudence ni réserves documentaires, avec des arrondis intermédiaires différents.
- **GREEN** : dans une nouvelle session CLI ayant chargé le skill, l’agent a produit **476 € / 376 €** et **498 € / 398 €**, distingué les nets et nommé l’attestation fiscale/prérempli comme pièce décisive.
- **Cas limite** : avec 14 000 € de net fiscal fictif, l’agent a obtenu droits **82 €**, décote brute **878 €**, décote plafonnée **82 €**, impôt **0 €**.
- **Hook** : **11 prompts positifs et 4 négatifs** validés, injection unique par session, TOML et Python valides. Les variantes « calcule », « calcul », « calculer » et les déterminants naturels sont couvertes.
- **Refactor du hook** : après des échecs sur des formulations naturelles, la phrase rigide a été remplacée par deux signaux simples — « calcul » et « impôt » dans la même phrase — avec tests de faux positifs et de limite entre phrases.
- **Refactor** : un essai avec un long script a expiré sur une coquille ; la procédure impose désormais une vérification manuelle ou un script court et une lecture de l’erreur avant relance.
- **Indexation** : la session interactive courante peut nécessiter `/reload` ; une nouvelle session CLI charge le skill depuis le disque. Les `knowledge_folders` natifs étant vides dans ce CLI, un pointeur explicite a été ajouté à `~/.vibe/AGENTS.md` et vérifié dans une nouvelle session.

## Validation HTML/PDF effectuée le 2026-12-22

- **RED initial** : `python tests/verify_html.py` échouait parce que le template et les instructions HTML/PDF étaient absents.
- **GREEN** : après ajout, la même commande passe, y compris sur une fiche entièrement fictive dont tous les jetons ont été remplacés. Le parsing HTML strict et les contrôles de contenu passent ; le bouton, `@page`, `@media print` et l’absence de scripts/styles externes sont vérifiés.
- **Limite** : cette passe valide la structure et le contenu statiques, pas le rendu visuel d’un PDF. Pour un livrable réel, l’aperçu d’impression HTML et toutes les pages du PDF restent à inspecter avant annonce.
