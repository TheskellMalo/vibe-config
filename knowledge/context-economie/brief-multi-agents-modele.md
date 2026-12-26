# Modèle de BRIEF multi-agents

> Référencé par `KNOWLEDGE.md` (ce dossier), règles 7–10. À copier-adapter pour toute session déléguant à N sous-agents. Version 2026-12-24, issue de l'audit de la session `a9239f52`.

## 1. Environnement (obligatoire — règle 7)
- Contournements connus à recopier tels quels : `LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu <commande>` pour `pdftotext` / `soffice` sous Vibe Desktop Linux (erreur `GLIBCXX_3.4.32 not found`, libstdc++ embarqué).
- Outils absents et replis : pas d'`openpyxl` ni `pip` → parser le xlsx en `zipfile` + `xml.etree` ; pas de lib Markdown → convertisseur ciblé.
- Particularités des sources : ex. extraction PDF perdant le glyphe € → restauration contextuelle ; tables éclatées sur plusieurs lignes.
- **Règle durable** : tout nouveau contournement découvert en cours de session est ajouté à cette section ET remonté dans `KNOWLEDGE.md`.

## 2. Contrat commun (une seule copie, partagée par tous les lots)
- Règles éditoriales/méthode, formats de sortie, conventions de badges ou d'identifiants stables.
- Table des corrections / valeurs de référence avec identifiants (ne jamais inventer une valeur manquante : mention **À ARBITRER** / **À DOCUMENTER**).

## 3. Découpage des lots
- Pour chaque sous-agent : chemins exacts des fichiers sources de SON lot, taille, et extraits à privilégier (`grep`/`cut` ciblé — ne jamais lire en entier un gros CSV/JSON).
- Noms de fichiers normalisés dès la génération (NFKD → ASCII).

## 4. Consignes de production
- Écrire uniquement ses fichiers de sortie ; ne jamais modifier la source de vérité ni les fichiers des autres lots.
- Progression persistante : écrire au fur et à mesure, pas tout en mémoire jusqu'à la fin.
- Autocontrôle consigné dans un commentaire en fin de chaque fichier (contrôles exécutés + doutes laissés ouverts).
- Scripts : `py_compile` + test sur échantillon avant exécution.

## 5. Réponse finale du sous-agent (compressée — règle 8)
- ≤ 10 lignes : fait / bloqué / prochaine étape / doutes ouverts.
- Tout le détail reste dans les fichiers ; le parent ne reçoit pas de copie brute.

## 6. Vérification parent (règles 5 et 10)
- Contrôle global unique par script ; rapport écrit dans un fichier, le parent ne lit que le résumé.
- Motifs de contrôle excluant les faux positifs connus (ex. « M » majuscule = millions).
- Parité des identifiants/valeurs entre source et livrable (comptages comparés, pas de relecture integrale).
