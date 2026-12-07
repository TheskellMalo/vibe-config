# skills

Pack de **53 skills** pour Mistral Vibe (format Agent Skills), prêt à déployer.

- `Vibe-Skills-Pack-2026-12-06.zip` — l'archive des skills (voir `MANIFEST.md` à l'intérieur du zip pour le détail des 53 skills)
- `DEPLOIEMENT.md` — consignes de déploiement : import en ligne dans Vibe (Contexte → Skills → Importer) ou installation en local dans `~/.vibe/skills/`

Récupération : `git pull`, puis suivre `DEPLOIEMENT.md`.

---

## Skills ajoutés individuellement (2026-12-06)

- `skills/candidature-automation/` — campagne d'emails de candidature (TSSR, 3D modeling, générique tout métier), copié tel quel depuis le registre Vibe en ligne.
- `skills/notion-conventions/` — conventions de mise en forme Notion de TheSkell, copié tel quel depuis le registre Vibe en ligne.

## Processus (pour futures mises à jour / futurs skills)

- `PROCESSUS-CONVERSION.md` — pipeline de conversion des skills (Claude/archive → Vibe) : analyse, règles d'adaptation, validation, installation, pack.
- `PROCESSUS-OPTIMISATION-TOKENS.md` — audit et optimisation des tokens (divulgation progressive, éclatement des gros SKILL.md en `references/`), résultats mesurés, checklist pour futurs skills.

> Note : un pack optimisé `Vibe-Skills-Pack-2026-12-06-v2.zip` (corps de skills éclatés, −63 % de tokens à l'activation max) a été généré le 2026-12-06 ; à pousser ici pour remplacer la v1.
