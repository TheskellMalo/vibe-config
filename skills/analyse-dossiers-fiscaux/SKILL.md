---
name: analyse-dossiers-fiscaux
description: "Use when analyzing personal tax or administrative documents (fiches de paie, bulletins de salaire, relevés ARE/France Travail, attestations, avis d’imposition) to determine taxable income, calculate an impôt, prepare a déclaration or produce a verified fiscal PDF or a designed HTML fiche with a print/save-as-PDF option. Also use for requests mentioning net fiscal, net imposable, net social, PAS, case 1AP, allocation chômage, fiche d’imposition, régularisation fiscale, mise en page HTML ou téléchargement PDF. The workflow requires local-first privacy, primary sources, explicit uncertainty scenarios, independent arithmetic checks and verification of the final artifact."
user-invocable: true
---

# Analyse de dossiers fiscaux et administratifs

## Objet

Traiter une demande du type « analyse mes fiches de paie et mes relevés, calcule mon impôt et produis une fiche/PDF », sans transformer une estimation en avis fiscal définitif. La procédure détaillée et les gabarits sont dans [`PROCEDURE.md`](PROCEDURE.md) ; pour une mise en page HTML avec option d’impression/enregistrement PDF, partir de [`templates/fiche-fiscale.html`](templates/fiche-fiscale.html). Le cas de non-régression fictif est dans [`tests/cas-fictif.md`](tests/cas-fictif.md).

## Règles non négociables

1. **Distinguer les montants** : brut, net fiscal/imposable avant PAS, net social, net à payer avant IR, PAS et net effectivement versé ne sont pas interchangeables. Relever le libellé exact de chaque document.
2. **Protéger les données** : traiter les documents personnels localement. Ne jamais transmettre leur contenu, un identifiant, une adresse, un NIR, un IBAN ou un montant personnel à un moteur de recherche, un simulateur ou un service externe. La consultation de sources publiques avec des requêtes génériques reste possible ; utiliser des cas entièrement fictifs pour les tests externes.
3. **Ne pas présumer une règle fiscale** : une attestation de paiement n’est pas une attestation fiscale ; un net bancaire n’est pas automatiquement le net imposable ; une retenue appelée « retraite » n’est déductible que si la règle applicable et sa qualification sont établies.
4. **Sources primaires d’abord** : BOFiP/CGI, impots.gouv.fr, Legifrance/JO, France Travail/Unédic et documentation DGFiP selon la question. Une réponse de moteur de recherche ou un article secondaire sert de piste, jamais de preuve finale.
5. **Rendre l’incertitude visible** : si une pièce ou une interprétation change le résultat, calculer un scénario principal et un scénario de prudence, ou poser une question précise si seule l’utilisateur peut débloquer le point. Ne jamais moyenner les scénarios ni présenter une fourchette comme un montant certain.
6. **Ne pas agir au-delà de l’autorisation** : ne pas déclarer, envoyer, publier, payer ou écraser un fichier sans l’autorisation explicite correspondante. Préserver les originaux et faire une sauvegarde avant tout remplacement.
7. **Vérifier le livrable réel** : contrôler les calculs indépendamment, puis rouvrir le fichier à son chemin final (format, texte, pagination, rendu visuel et absence de données sensibles). Un brouillon validé ne suffit pas.
8. **Garder le HTML autonome et honnête sur le PDF** : pour une fiche design, utiliser le gabarit local `templates/fiche-fiscale.html`, sans CDN, police distante ni script externe. Le bouton « Imprimer / télécharger en PDF » appelle `window.print()` ; le gabarit masque les commandes à l’impression et le bouton ouvre le dialogue du navigateur, où l’utilisateur choisit « Enregistrer au format PDF ». Ne jamais présenter ce dialogue comme un PDF déjà généré.

## Workflow obligatoire

### 1. Cadrer la demande et les autorisations

- Identifier l’année des revenus, l’année d’imposition, la situation familiale, le foyer fiscal, la résidence fiscale et le périmètre demandé (IR seul ou autres prélèvements).
- Identifier le livrable, son format, son chemin et les actions autorisées : lecture seule, création locale, remplacement, envoi ou dépôt. Pour un HTML design, préciser si l’utilisateur veut seulement le fichier HTML ou aussi le PDF obtenu via son dialogue d’impression.
- Créer une todo pour toute tâche comportant plusieurs étapes. Demander seulement les informations qu’un utilisateur peut seul fournir et qui changent réellement le résultat.

### 2. Inventorier et extraire les pièces

- Lister les documents, leurs dates, leurs périodes couvertes et leur nature ; repérer les doublons, pages répétées, scans et annexes sans rapport.
- Extraire le texte localement et conserver une référence fichier/page/ligne pour chaque montant. Visualiser les pages dont la mise en page ou le scan peut changer le sens.
- Constituer un tableau par période : jours, brut, cotisations/retenues, net fiscal, net social, net avant/après PAS, PAS et date de paiement.
- Rapprocher les sommes des cumuls imprimés et recalculer les totaux indépendamment. Marquer explicitement toute valeur reconstituée ou manquante.

### 3. Qualifier les revenus et les pièces décisives

- Construire un glossaire des montants avant tout calcul. Pour les salaires, utiliser le net fiscal avant PAS lorsque c’est la consigne ou la règle applicable.
- Pour les allocations, déterminer la base imposable à partir des textes et des retenues réellement affichées : cotisations déductibles, CSG/CRDS, retraite complémentaire et PAS.
- Vérifier la nature exacte d’une indemnité de rupture (fin de CDD, prime de précarité, licenciement CDI, congés payés, etc.) avant d’appliquer une exonération.
- Identifier la pièce qui trancherait une incertitude : attestation fiscale annuelle, déclaration préremplie, relevé manquant ou confirmation de l’organisme.

### 4. Recherche sans fuite et avec traçabilité

- Formuler une question juridique précise par point : juridiction, année, catégorie de revenu et traitement demandé.
- Ouvrir la source primaire, relever la section/paragraphe, la version ou la date, l’URL et une citation courte. Consigner les sources contradictoires au lieu de choisir silencieusement.
- Vérifier le statut d’un texte : proposé, adopté, promulgué, publié au JO, modifié ou frappé par une décision ; vérifier aussi la date des paramètres du simulateur.
- Pour une interprétation à fort impact, demander une revue indépendante qui tente de réfuter la méthode, puis vérifier ses arguments dans les sources primaires.
- Appliquer les méthodes de [`~/.vibe/knowledge/recherche-documents-sensibles/KNOWLEDGE.md`](../../knowledge/recherche-documents-sensibles/KNOWLEDGE.md) : lots de recherche, état persistant, test décisif des blocages et reprise calme après échec.

### 5. Calculer avec des hypothèses explicites

- Fixer les paramètres de l’année et leur statut avant de calculer. Ne jamais réutiliser des seuils ou une décote d’une autre année sans vérification.
- Séparer : revenus retenus → déductions → revenu brut global → droits simples → décote plafonnée → impôt net → PAS imputé → solde.
- Utiliser des décimaux exacts et les règles d’arrondi applicables ; ne pas mélangeer centimes et euros arrondis. Tester au moins un cas nominal et un cas limite (seuil, impôt nul ou décote supérieure aux droits).
- Recalculer depuis les totaux sources avec un second calcul indépendant, manuel ou sous forme de script court. Pour un cas simple, ne pas construire de framework ni multiplier les scripts ; en cas d’écart ou d’erreur, lire la cause avant de relancer.
- Si le doute est matériel, présenter les scénarios côte à côte avec leurs hypothèses et leurs pièces de confirmation.

### 6. Produire et contrôler le livrable

- Faire figurer dans le document : caractère indicatif, hypothèses, tableau des sources, formules, scénarios, réserves, URLs et actions restantes.
- Utiliser le format demandé et une mise en page lisible : tableaux assez larges, montants français non coupés, sauts de page contrôlés et métadonnées sans données sensibles.
- Pour un livrable HTML, copier `templates/fiche-fiscale.html` hors du dossier de livraison tant qu’il est en brouillon, remplacer tous les jetons `{{...}}` par le contenu validé et conserver une page autonome : styles intégrés, aucune ressource externe et aucune donnée personnelle envoyée à un service de rendu.
- Conserver la structure sobre du gabarit : en-tête, synthèse, montants et preuves, calculs, scénarios/réserves, sources et actions. Garder `@page` en A4, `@media print`, les cartes et lignes insécables, les montants en `white-space: nowrap` et les URLs avec `overflow-wrap: anywhere`. Ne laisser aucun code source, bloc SVG brut ou jeton visible dans le rendu.
- Laisser le bouton écran « Imprimer / télécharger en PDF » appelant `window.print()` et masquer la barre `.no-print` à l’impression. Expliquer que l’utilisateur doit choisir « Enregistrer au format PDF » ; ne jamais annoncer un PDF comme généré si le fichier n’existe pas ou n’a pas été contrôlé.
- Sauvegarder l’ancien fichier avant remplacement. Après copie, vérifier le fichier final lui-même : hash/format, texte extrait, calculs, pages rendues et recherche d’identifiants interdits. Pour le HTML, contrôler aussi les jetons restants, les ressources externes et l’aperçu d’impression ; pour le PDF, inspecter visuellement toutes les pages.
- Nettoyer les extraits temporaires sensibles et arrêter les processus lancés. Ne remplacer une version validée que par une version ayant passé les mêmes contrôles.

### 7. Répondre et capitaliser

- Répondre dans la langue de l’utilisateur, de façon concise : chemin du livrable, résultat principal, scénario de prudence éventuel, réserves et actions restantes.
- Après tout incident ou nouvelle méthode, mettre à jour le skill ou la knowledge concernée dans la foulée ; ne pas laisser la leçon uniquement dans la conversation.

## Critères de sortie

La tâche est terminée seulement si les montants sources sont rapprochés, les hypothèses et incertitudes sont écrites, les calculs sont indépendants et reproductibles, le fichier final est relu à son emplacement et aucune action externe non autorisée n’a été effectuée. Pour un livrable HTML/PDF, le gabarit autonome, l’absence de jetons et de ressources externes, le bouton d’impression masqué à l’impression et le rendu final sont également vérifiés ; un PDF n’est annoncé que s’il existe et a été inspecté.
