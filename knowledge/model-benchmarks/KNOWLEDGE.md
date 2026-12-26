# Analyse comparative des modèles Vibe — Décembre 2026

> Source : benchmarks [Artificial Analysis](https://artificialanalysis.ai), connaissances modèles, déc. 2026.

## Modèles disponibles dans Vibe

| Alias | Modèle | Thinking min | Thinking max | Dans config |
|---|---|---|---|---|
| `mistral-5-0-nano` | Mistral 5 Nano (Preview) | low | max | ✅ |
| `mistral-5-0-flash` | Mistral 5 Flash (Preview) | low | max | ✅ (actif) |
| `mistral-large-4-0` | Mistral Large 4 | low | high | ✅ |
| `zai-glm-5-3` | GLM 5.3 (Mistral Hosted) | low | max | ✅ |
| `zai-glm-5-3-flash` | GLM 5.3 Flash (Mistral Hosted) | low | max | ✅ |
| `deepseek-v4-1-flash-1017` | DeepSeek V4.1 Flash (Mistral Hosted) | off | max | ✅ |
| `mistral-medium-3.5` | Mistral Medium 3.5 (legacy) | high | high | ✅ |

---

## Fiches modèles

### Mistral 5 Nano (`mistral-5-0-nano`)
- **Intelligence Index AA** : ~34
- **Coding Agent Index AA** : ~49 (surprenant, au-dessus de Flash)
- **Vitesse** : ~7.8 min/tâche (le plus rapide)
- **Prix** : le moins cher, très efficient
- **Forces** : rapidité maximale, coût minimal, étonnamment bon en coding
- **Faiblesses** : intelligence générale inférieure, moins adapté au raisonnement complexe

### Mistral 5 Flash (`mistral-5-0-flash`)
- **Intelligence Index AA** : ~40 (meilleur open weights hors Chine)
- **Coding Agent Index AA** : ~43
- **Vitesse** : ~14.8 min/tâche
- **Prix** : ~$0.105–$0.57/tâche (prix introducteur)
- **Forces** : meilleur rapport intelligence/prix, rapide, excellent en raisonnement
- **Faiblesses** : version Preview, coding index légèrement inférieur à Nano/DeepSeek

### DeepSeek V4.1 Flash (`deepseek-v4-1-flash-1017`)
- **Intelligence Index AA (max)** : ~40
- **Coding Agent Index AA** : ~49 (top open-weight, à égalité avec les meilleurs)
- **Vitesse** : ~23.1 min/tâche (plus lent)
- **Prix** : ~$0.18/M tokens (blended, très bon marché)
- **Forces** : meilleur coding index, très bon marché, supporte thinking "off"
- **Faiblesses** : plus lent, moins adapté aux tâches urgentes

### Mistral Large 4 (`mistral-large-4-0`)
- **Architecture** : 1T paramètres, 52B actifs, nativement multimodal, open weights
- **Intelligence Index AA (high)** : ~24 (AA) / ~38 (sources tierces)
- **DeepSWE v1.1** : 61.7% · **SWE-Atlas-QnA** : 59.4% · **Terminal-Bench 4.0** : 28.3%
- **Vitesse** : ~16 min/tâche
- **Prix** : ~$1.36/M input, ~$4.18/M output (~$2.06/tâche — le plus cher)
- **Forces** : excellent coding agent/cyber/juridique, nativement multimodal, open weights
- **Faiblesses** : coûteux, Intelligence Index AA inférieur aux Flash récents, plus lent

### GLM 5.3 (`zai-glm-5-3`)
- **Intelligence Index AA (max)** : ~32–45 (varie selon source)
- **Terminal-Bench 4.0** : 41.9% · **SWE-Bench Pro V2** : 95.6
- **Vitesse** : ~41s TTFT, ~100 tok/s
- **Prix** : ~$1.40/M input, ~$4.40/M output
- **Forces** : excellent en coding (SWE-Bench Pro), bonne intelligence
- **Faiblesses** : coûteux, TTFT élevé, déprécié au profit de GLM-5.4

### GLM 5.3 Flash (`zai-glm-5-3-flash`)
- **Intelligence Index AA** : ~26–28 (le plus bas)
- **Vitesse** : ~49–73 tok/s
- **Prix** : ~$0.15/M input, ~$0.50/M output (le moins cher)
- **Forces** : coût minimal, vitesse correcte, idéal fort volume
- **Faiblesses** : intelligence la plus basse, moins précis sur tâches complexes

### Mistral Medium 3.5 (`mistral-medium-3.5`)
- **Statut** : legacy, non maintenu dans les plans Free/Pro
- **Recommandation** : ne plus utiliser, remplacé par Mistral 5 Flash/Nano

---

## Tableau récapitulatif

| Modèle | Intelligence | Coding | Vitesse | Prix | Thinking |
|---|---|---|---|---|---|
| **Mistral 5 Nano** | 34 | **49** | **7.8 min** | € | low→max |
| **Mistral 5 Flash** | **40** | 43 | 14.8 min | €€ | low→max |
| **DeepSeek V4.1 Flash** | **40** | **49** | 23.1 min | € | off→max |
| **GLM 5.3** | 32–45 | 95.6 SWE | ~41s TTFT | €€€ | low→max |
| **GLM 5.3 Flash** | 26 | — | ~60 tok/s | **€** | low→max |
| **Mistral Large 4** | 24–38 | 61.7 DeepSWE | 16 min | €€€€ | low→high |

Légende : € = très bon marché · €€€€ = très cher
