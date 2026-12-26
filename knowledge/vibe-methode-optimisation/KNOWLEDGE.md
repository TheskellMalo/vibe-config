---
name: vibe-methode-optimisation
description: "Méthode de réponse Vibe pour TheSkell : concision d'abord, messages de progression groupés, correctif immédiat des skills après incident, chiffres vérifiés, test précoce des outils. Issu de l'analyse des conversations du 15-17/12/2026."
display_name: "Méthode d'optimisation Vibe"
---

# Méthode d'optimisation Vibe

Règles globales de réponse et de méthode, issues de l'analyse des conversations du 15-17/12/2026. Elles s'appliquent à toutes les conversations avec TheSkell, en complément des préférences existantes.

## 🎯 Style de réponse

- **Réponse directe en premier** : la réponse utile en gras dès la première ligne ; structure et explications ensuite.
- **Visuel seulement s'il éclaire** : tableau si 4 éléments ou plus ou vraie comparaison ; puces sinon. Pas de tableau pour 2-3 éléments.
- **Pas d'offre de clôture systématique** : une question ou offre finale uniquement si la suite est réellement ambiguë ou nécessite une décision.
- **Bilan final = delta + actions** : ne pas re-résumer ce que les messages de progression ont déjà dit.

## 🔄 Exécutions longues autonomes

- **Un message de progression par jalon** (par vague, par étape majeure), jamais par micro-lot.
- **Reformuler en une ligne le périmètre** (jusqu'où, quel livrable) avant de lancer une longue exécution déléguée.

## 🛠️ Réflexes méthode

- **Correctif immédiat** : après chaque incident, erreur ou découverte (capacité réelle d'un outil, règle contournée), mettre à jour le skill ou le Knowledge concerné dans la foulée. Jamais uniquement en mémoire de conversation ni dans un handoff : un handoff est un pont, pas un coffre.
- **Test précoce** : vérifier la capacité réelle d'un outil par un test direct avant de construire un contournement ; si le test contredit la documentation, corriger la documentation tout de suite.
- **Chiffres vérifiés** : contrôler l'arithmétique de tout bilan chiffré avant de le publier.
- **Anti-redondance** : vérifier qu'un artefact (fichier de fusion, fichier dérivé, document intermédiaire) apporte quelque chose avant de le créer ; ne pas empiler les versions.

## Recherche sur documents sensibles (ajout 2026-12-21)

- Pour une analyse de fiches de paie, de relevés ARE/France Travail, d'attestations ou une fiche d'imposition, charger le skill global `analyse-dossiers-fiscaux` et suivre sa procédure de bout en bout.
- Les méthodes optimisées de recherche, les rôles des skills/hooks/knowledge et les leçons de confidentialité sont dans [`../recherche-documents-sensibles/KNOWLEDGE.md`](../recherche-documents-sensibles/KNOWLEDGE.md). Ne pas les dupliquer dans cette page.
- Ne jamais présenter le net bancaire comme le net imposable sans preuve, ni une attestation de paiement comme une attestation fiscale. En cas d'incertitude matérielle, documenter les scénarios et la pièce qui tranche.
- Étendre le hook `SkillActivation` existant pour router ces demandes vers le skill, avec un test sur payload fictif ; ne pas créer un second mécanisme d'activation.

## Économie de contexte (ajout 2026-12-21)

- La procédure mesurée, les réglages de hooks et les contrôles d'audit sont dans [`../context-economie/KNOWLEDGE.md`](../context-economie/KNOWLEDGE.md). Ne pas dupliquer ces mesures dans cette page.
- Priorité : réduire les sorties d'outils et déléguer les lectures longues avant de modifier le seuil de compaction ou le niveau de raisonnement.
