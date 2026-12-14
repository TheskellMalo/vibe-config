# Concise Responses : mémoire

Hook actif : `Concise Responses` (pre_agent) dans `~/.vibe/hooks.toml`.
À chaque tour, il injecte dans le contexte de l'agent la règle de réponse de
TheSkell : ne jamais détailler les étapes intermédiaires (commandes exécutées,
fichiers lus, raisonnement étape par étape) et présenter uniquement le résultat
final demandé, de façon concise et peu verbeuse.

## Contrat technique

- Entrée : payload JSON du hook lu sur stdin (obligatoire).
- Sortie : JSON `hook_specific_output.additional_context` contenant la règle à injecter.
- Aucun `.md` n'est requis au fonctionnement : Vibe lit `hooks.toml`, exécute la
  `command` (ici `concise-responses.ps1`) et injecte le texte produit. Ce fichier
  sert de doc/mémoire, comme `token-optimization.md` pour l'autre hook.

## Historique

- 2026-12-13 21:06 : création du hook et du script `concise-responses.ps1`.
  Chemin sur-échappé dans `hooks.toml` (`C:\\\\Users\\\\...`, 4 antislashs au lieu
  de 2, contre 2 pour « Token Optimization ») : à corriger, puis `/reload` dans Vibe,
  car un `hooks.toml` modifié nécessite un rechargement.
- 2026-12-14 : la règle est aussi enregistrée durablement dans les préférences
  Knowledge de TheSkell (« Concision des réponses »), donc active dans toutes les
  conversations, même sans le hook local (mobile, autre client).

## Règles concrètes pour l'agent

1. Ne jamais narrer les étapes intermédiaires : ni commandes exécutées, ni fichiers
   lus, ni raisonnement étape par étape.
2. Présenter uniquement le résultat final demandé.
3. Rester concis et peu verbeux ; structure visuelle (tableaux, titres) quand utile.
