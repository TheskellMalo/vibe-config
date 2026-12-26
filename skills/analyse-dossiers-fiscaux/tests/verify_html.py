#!/usr/bin/env python3
"""Contrôle RED/GREEN du livrable HTML/PDF, avec des données entièrement fictives.

Usage : python tests/verify_html.py [chemin-du-html-genere]
Le contrôle porte sur le template et la procédure, puis sur le HTML final si un
chemin est fourni. Il ne transmet aucune donnée à un service externe.
"""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
TEMPLATE = ROOT / "templates" / "fiche-fiscale.html"


def require(text: str, needle: str, label: str, errors: list[str]) -> None:
    if needle not in text:
        errors.append(f"{label} : « {needle} » absent")


def main() -> int:
    errors: list[str] = []
    skill = (ROOT / "SKILL.md").read_text(encoding="utf-8")
    procedure = (ROOT / "PROCEDURE.md").read_text(encoding="utf-8")

    require(skill, "templates/fiche-fiscale.html", "SKILL.md", errors)
    require(procedure, "templates/fiche-fiscale.html", "PROCEDURE.md", errors)
    require(procedure, "window.print()", "PROCEDURE.md", errors)
    require(procedure, "Enregistrer au format PDF", "PROCEDURE.md", errors)

    if not TEMPLATE.is_file():
        errors.append(f"template manquant : {TEMPLATE}")
    else:
        html = TEMPLATE.read_text(encoding="utf-8")
        for needle in (
            "<!doctype html>",
            "@page",
            "@media print",
            "window.print()",
            "Imprimer / télécharger en PDF",
            "no-print",
            "{{TITRE}}",
            "{{CONTENU_SOURCES}}",
        ):
            require(html, needle, "template HTML", errors)
        if re.search(r"<script\b[^>]*\bsrc\s*=", html, re.IGNORECASE):
            errors.append("template HTML : script externe interdit")
        if re.search(r"<link\b[^>]*\bhref\s*=\s*[\"']https?://", html, re.IGNORECASE):
            errors.append("template HTML : feuille de style externe interdite")

    if len(sys.argv) > 1:
        final_path = Path(sys.argv[1])
        if not final_path.is_file():
            errors.append(f"HTML final introuvable : {final_path}")
        else:
            final_html = final_path.read_text(encoding="utf-8")
            if re.search(r"\{\{[A-Z0-9_]+\}\}", final_html):
                errors.append("HTML final : jeton {{...}} non remplacé")
            require(final_html, "window.print()", "HTML final", errors)
            require(final_html, "@media print", "HTML final", errors)

    if errors:
        print("RED — livrable HTML/PDF incomplet :")
        for error in errors:
            print(f"- {error}")
        return 1
    print("GREEN — structure HTML, option PDF et contrôles documentaires présents.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
