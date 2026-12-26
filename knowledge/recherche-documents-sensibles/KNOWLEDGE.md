---
name: recherche-documents-sensibles
description: "Méthodes optimisées pour analyser des documents personnels ou fiscaux sans fuite de données : sources primaires, recherche par lots, revue contradictoire, calcul indépendant, skills, hooks et capitalisation. À appliquer avec le skill analyse-dossiers-fiscaux et à réutiliser pour toute recherche documentaire sensible. Issu de l’analyse de la conversation du 21/12/2026."
display_name: "Recherche optimisée sur documents sensibles"
---

# Recherche optimisée sur documents sensibles

## Principe directeur

**Local d’abord, preuves datées, incertitude explicite, vérification du livrable final.** Une réponse bien présentée ne compense ni une mauvaise assiette, ni une source secondaire, ni un fichier non relu.

Cette knowledge complète le skill `~/.vibe/skills/analyse-dossiers-fiscaux/SKILL.md`. Elle contient les leçons réutilisables ; la procédure opérationnelle détaillée reste dans ce skill pour éviter deux sources de vérité divergentes.

## 1. Skills : porter la procédure, pas le récit

- Un skill doit contenir une technique réutilisable et ses critères de sortie, pas le récit nominatif d’une conversation.
- Sa `description` est un pointeur de routage : elle doit nommer les documents, symptômes et mots de la demande (`fiches de paie`, `ARE`, `net imposable`, `case 1AP`, `fiche d’imposition`).
- Garder les étapes communes dans `SKILL.md` ; déplacer les longues références, gabarits et cas de test dans des fichiers liés lus à la demande.
- Tester le skill sur un cas fictif avant déploiement : observer un échec sans skill (RED), puis faire passer le même cas avec le skill (GREEN), et ajouter un cas limite.
- Après un incident, corriger le skill ou la knowledge concernée immédiatement. Un handoff ou une conversation ne remplace pas une procédure durable.

## 2. Hooks : automatiser le routage et les garde-fous, pas le jugement fiscal

- Utiliser un hook `pre_agent` de type `SkillActivation` pour détecter des déclencheurs explicites et injecter le bon skill. Le hook existant `~/.vibe/hooks/tools/skill_activation.py` est à étendre plutôt qu’à dupliquer.
- Réserver les hooks `pre_tool` stricts aux interdictions techniques sûres et réversibles. Ne pas confier à une regex une décision juridique, comptable ou fiscale.
- Les hooks non critiques doivent rester **fail open** ; une erreur de hook ne doit pas faire perdre une session ni exposer un document.
- Ne jamais écrire dans un hook les contenus de documents personnels, des jetons ou des identifiants. Le payload et les journaux peuvent eux aussi contenir des données sensibles.
- Tester un hook directement avec un payload JSON fictif, puis vérifier son état par session. Un `hooks.toml` modifié est pris en compte à la **nouvelle session**, pas nécessairement à chaud.
- Mesurer le coût : un `additional_context` injecté persiste et consomme des tokens à chaque tour. Ne pas activer un gros skill pour un mot ambigu.

## 3. Knowledge : conserver les leçons et les preuves

- Une knowledge garde les méthodes, les registres de sources, les incidents datés et les critères de validation. Elle ne doit pas devenir un journal intime de session.
- Relier les documents par des pointeurs explicites ; ne pas supposer qu’un dossier knowledge est chargé automatiquement s’il n’est pas listé par l’environnement.
- Dans le CLI vérifié le 21/12/2026, `knowledge_folders` était vide : le pointeur actif est donc `~/.vibe/AGENTS.md`, section « Recherche documentaire sensible », qui référence ce fichier et le skill. Cette présence a été vérifiée dans une nouvelle session.
- Une leçon doit indiquer le test qui la valide et la date de la découverte. Supprimer les doublons et les artefacts intermédiaires sans valeur.
- Ne jamais copier dans un exemple de skill ou de knowledge une adresse, un NIR, un IBAN, un e-mail, un identifiant de dossier ou des montants personnels.

## 4. Méthode de recherche optimisée

### 4.1 Commencer par la question décisive

Écrire une question par point incertain :

```text
juridiction + année + catégorie de revenu + retenue ou indemnité + traitement demandé
```

Exemple fictif : « Quelle base imposable appliquer à une allocation de remplacement lorsque le relevé affiche un brut, une retenue de retraite complémentaire et aucune CSG/CRDS ? »

### 4.2 Hiérarchiser les preuves

1. Loi, règlement et Journal officiel.
2. BOFiP, CGI et notices DGFiP.
3. Documentation de l’organisme payeur.
4. Documentation technique officielle de déclaration ou de préremplissage.
5. Articles et réponses de moteur de recherche : pistes seulement.

Pour chaque affirmation déterminante, conserver : source, section/paragraphe, version/date, citation courte, URL, date de consultation et niveau de confiance. Ouvrir la source originale au lieu de recopier la synthèse du moteur.

### 4.3 Faire des lots et persister l’état

- Traiter les recherches par petits lots et sauvegarder l’état après chaque passe dans un scratchpad ou un fichier de travail.
- Consommer immédiatement les URLs signées, jetons et résultats à durée de vie courte.
- Après un échec ou un rate-limit, noter ce qui est acquis, attendre brièvement et reprendre plus calmement ; ne pas réémettre la même rafale.
- Face à un blocage, exécuter un test unique et décisif qui lit la vraie erreur avant de construire un contournement.
- Borner les scripts de vérification : pour un calcul simple, préférer une vérification manuelle ou un script court. Une coquille dans un long script ne doit pas déclencher une série de réécritures ; lire l’erreur, corriger la cause et s’arrêter si le budget ou le nombre d’essais est atteint.

### 4.4 Faire réfuter la méthode

Pour une interprétation à fort impact, délèguer une revue indépendante avec pour mission de prouver que la méthode est fausse. Lui demander une conclusion courte, des citations et un niveau de certitude. Vérifier ensuite les sources décisives soi-même : le rapport d’un agent n’est pas une source primaire.

Si deux revues raisonnables divergent, conserver les deux arguments et calculer les scénarios correspondants. La pièce qui tranchera doit être nommée : attestation fiscale annuelle, préremplissage, relevé manquant ou confirmation de l’organisme.

### 4.5 Vérifier le statut dans le temps

Distinguer : proposition, texte adopté, texte promulgué, publication au JO, décision constitutionnelle et paramètres effectivement utilisés par un simulateur. Dater chaque constat. Ne pas présenter des paramètres provisoires comme définitifs et ne pas réutiliser ceux d’une autre année sans contrôle.

## 5. Leçons tirées du cas fiscal analysé

Ces leçons sont généralisées et ne contiennent aucun montant personnel :

- **Net bancaire ≠ net fiscal.** Le net social, le net à payer avant IR, le net après PAS et le net imposable répondent à des questions différentes.
- **Attestation de paiement ≠ attestation fiscale.** La première prouve des versements ; la seconde ou le préremplissage donne le montant à déclarer.
- **Couverture des pièces à vérifier séparément.** Une attestation générale peut couvrir décembre alors que les relevés détaillés s’arrêtent en octobre. Reconstituer un mois manquant seulement avec des paramètres identiques, le marquer et demander le relevé si une preuve ligne à ligne est nécessaire.
- **Une retenue nommée “retraite” n’est pas automatiquement déductible.** Il faut qualifier sa nature et sa base dans les textes ; une combinaison de sources générales peut laisser une incertitude réelle.
- **Une revue indépendante peut conclure différemment.** Dans ce cas, une estimation principale accompagnée d’un scénario de prudence est plus honnête qu’un montant unique présenté comme certain.
- **Un simulateur officiel peut être en retard sur la loi adoptée.** Tester sa mécanique avec des cas fictifs, puis appliquer les paramètres datés et sourcés séparément.
- **Les arrondis doivent être tracés étape par étape.** BOI-IR-LIQ-20-20-40 § 50 indique que la base et l’impôt se calculent à l’euro le plus proche et que chaque élément modifiant la base ou la cotisation est arrondi (source consultée le 21/12/2026 : https://bofip.impots.gouv.fr/bofip/2496-PGP.html/identifiant=BOI-IR-LIQ-20-20-40-20180704). Dans le cas de référence, arrondir le RBG, les droits et la décote avant de les combiner, plutôt que d’arrondir seulement le total final ; revérifier la version applicable.
- **Les longs agents de recherche peuvent tourner sans conclure.** Après un délai raisonnable, interrompre le tour, demander une conclusion courte à partir des sources déjà réunies et vérifier le résultat ; ne pas interroger indéfiniment.
- **Un PDF doit être contrôlé visuellement et à son chemin final.** Les tableaux trop étroits, les espaces insécables et les sauts de page ne se détectent pas avec le seul texte extrait.
- **Nettoyer après livraison.** Supprimer les extraits sensibles temporaires, arrêter les processus et revérifier que le livrable final reste lisible.

## 6. Checklist de recherche avant réponse

- [ ] Aucune donnée personnelle n’est partie vers un service externe.
- [ ] Chaque montant a une provenance ou une mention « reconstitué/hypothétique ».
- [ ] Les nets et le PAS sont distingués.
- [ ] Les sources décisives sont primaires, ouvertes, datées et citées.
- [ ] Les contradictions et le statut légal sont visibles.
- [ ] Une revue contradictoire a été faite pour toute interprétation à fort impact.
- [ ] Les scénarios et les arrondis sont recalculés indépendamment.
- [ ] Le livrable final est relu après copie et les fichiers temporaires sont nettoyés.
