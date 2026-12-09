# Consignes de déploiement — Vibe Skills Pack 2026-12-06

## Contenu du dépôt

- `Vibe-Skills-Pack-2026-12-06.zip` : archive de **53 skills** au format Agent Skills (un dossier par skill à la racine du zip, avec `SKILL.md` + fichiers support, plus `README.md` et `MANIFEST.md` à la racine).
- Le zip a été reconditionné avec des séparateurs `/` : il s'extrait correctement sur **Windows, macOS et Linux**.

## Option 1 — Import en ligne dans Vibe (recommandé)

1. `git pull` ce dépôt et récupérer `Vibe-Skills-Pack-2026-12-06.zip`.
2. Ouvrir l'app Vibe → **Contexte** → **Skills** → **Mes skills**.
3. Cliquer **Importer** et sélectionner le fichier zip.
4. Les 53 skills apparaissent alors en ligne dans « Mes skills » (liés au compte) : utilisables dans toutes les sessions, sur toutes les machines. En cas de doublon de nom avec un skill déjà en ligne, la version du pack l'actualise.

## Option 2 — Déploiement en local

Extraire le zip, puis copier chaque dossier de skill dans :

- `~/.vibe/skills/<nom-du-skill>/` — scope utilisateur, chargé dans **toutes** les sessions (aucun trust supplémentaire requis) ; ou
- `.vibe/skills/<nom-du-skill>/` à la racine d'un projet — scope projet uniquement.

Puis `/reload` ou démarrer une nouvelle session. Pour alléger le contexte, un skill peut être désactivé via `disabled_skills = ["..."]` dans `config.toml`.

## Prérequis d'exécution de certains skills

- **Python 3.12+** pour `docx`, `pdf`, `pptx`, `xlsx`, `pdf-viewer`, `skill-evals` :
  `winget install -e --id Python.Python.3.12` puis
  `python -m pip install pypdf reportlab pypdfium2 pillow python-docx openpyxl python-pptx pyyaml`
  (voir `pdf-viewer/references/install-python.md` à l'intérieur du zip).
- **Connecteurs** à configurer dans Vibe selon les besoins : gmail, google drive/calendar, notion, github.

## Vérifications

- 53 dossiers de skills, chacun avec un `SKILL.md` à frontmatter valide (`name` = nom du dossier).
- `MANIFEST.md` (à la racine du zip) détaille chaque skill : nombre de fichiers et description.
- Les skills built-in de Vibe (`vibe:*`, `browser:*`, `desktop:*`, `vibe-security:*`) ne sont **pas** dans ce pack : ils sont fournis avec Vibe.

## Garde-fous intégrés

L'agent n'effectue jamais de paiement, d'appel téléphonique ni d'upload autonome ; les actions sensibles passent par le navigateur de l'utilisateur, avec consentement explicite.

## Licence

Chaque skill embarque sa `LICENSE.txt` (MIT) à la racine de son dossier.

## Prérequis Linux/macOS

- **Python 3.12+** pour `docx`, `pdf`, `pptx`, `xlsx`, `pdf-viewer`, `skill-evals` :
  `sudo dnf install python3 python3-pip` (Fedora) puis
  `python3 -m pip install pypdf reportlab pypdfium2 pillow python-docx openpyxl python-pptx pyyaml`.
- Les commandes des skills s'adaptent a l'OS (PowerShell sous Windows, bash sous Linux/macOS).
