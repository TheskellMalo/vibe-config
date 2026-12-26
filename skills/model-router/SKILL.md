---
name: model-router
description: "Route chaque demande vers le sous-agent/modèle le plus adapté selon la nature de la tâche, en se basant sur les benchmarks artificialanalysis.ai. À charger quand l'utilisateur demande d'utiliser le meilleur modèle pour une tâche, ou avant de déléguer du travail à un sous-agent."
---

# Model Router — Choix du modèle optimal par type de tâche

## Principe

Chaque type de tâche a un modèle optimal basé sur les benchmarks Artificial Analysis (déc. 2026).
Avant de traiter une demande ou de déléguer à un sous-agent, identifier le type de tâche
et utiliser le sous-agent correspondant.

## Table de routage

| Type de tâche | Sous-agent | Modèle | Thinking | Pourquoi |
|---|---|---|---|---|
| Question simple, lecture, petite édition | `quick` | mistral-5-0-nano | low | Plus rapide (7.8 min/tâche), moins cher |
| Écrire/modifier du code, tests, debug | `coder` | deepseek-v4-1-flash-1017 | high | Meilleur Coding Agent Index (~49) |
| Architecture, analyse complexe, raisonnement | `thinker` | mistral-5-0-flash | max | Meilleur Intelligence Index (~40) |
| Images, screenshots, documents visuels | `vision` | mistral-large-4-0 | high | Seul modèle nativement multimodal |
| Fort volume, budget serré | `budget` | zai-glm-5-3-flash | low | Moins cher (~$0.15/M input) |
| Revue de code, audit sécurité | `reviewer` | deepseek-v4-1-flash-1017 | max | Coding Index max + raisonnement max |

## Comment router

1. **Analyser la demande** : quel est le type de tâche principal ?
2. **Choisir le sous-agent** dans la table ci-dessus
3. **Déléguer** via `tools.agents` avec le `config_name` correspondant
4. **Si aucun sous-agent ne correspond parfaitement**, utiliser le modèle actif
   (mistral-5-0-flash) qui offre le meilleur compromis général

## Exemples

- "Lis ce fichier et résume-le" → `quick`
- "Implémente cette fonction" → `coder`
- "Quelle architecture pour ce système ?" → `thinker`
- "Analyse cette capture d'écran" → `vision`
- "Traite ces 500 fichiers" → `budget`
- "Review ce PR" → `reviewer`

## Benchmarks de référence (Artificial Analysis, déc. 2026)

| Modèle | Intelligence | Coding | Vitesse | Prix relatif |
|---|---|---|---|---|
| Mistral 5 Nano | 34 | **49** | **7.8 min** | € |
| Mistral 5 Flash | **40** | 43 | 14.8 min | €€ |
| DeepSeek V4.1 Flash | **40** | **49** | 23.1 min | € |
| GLM 5.3 | 32–45 | 95.6 SWE | ~41s TTFT | €€€ |
| GLM 5.3 Flash | 26 | — | ~60 tok/s | **€** |
| Mistral Large 4 | 24–38 | 61.7 DeepSWE | 16 min | €€€€ |
