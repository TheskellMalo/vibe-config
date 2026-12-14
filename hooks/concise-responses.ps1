# Concise Responses hook (pre_agent) — ajoute a chaque tour l'instruction de ne PAS
# detailler les etapes intermediaires (commandes executees, fichiers lus, raisonnement
# etape par etape) et de presenter uniquement le resultat final, de facon concise.
# Lit le payload JSON sur stdin (obligatoire pour le contrat), repond un JSON avec
# hook_specific_output.additional_context.

$raw = $input | Out-String
if (-not $raw) { exit 0 }

$ctx = "Regle de reponse de TheSkell : ne detaille jamais les etapes intermediaires (commandes executees, fichiers lus, raisonnement etape par etape). Fais le travail directement, puis presente uniquement le resultat final demande, de facon concise et peu verbeuse."

$resp = @{ hook_specific_output = @{ additional_context = $ctx } } | ConvertTo-Json -Compress -Depth 4
[Console]::Out.Write($resp)
exit 0
