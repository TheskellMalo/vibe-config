---
name: brand-guidelines
description: Applies Anthropic's official brand colors and typography to any generated document or file that may benefit from having Anthropic's look-and-feel. Use it when brand colors or style guidelines, visual formatting, or company design standards apply.
license: Complete terms in LICENSE.txt
---

> **Vibe environment**: available tools are `bash` (PowerShell; git-bash ships with Git for running .sh scripts), `read_file`/`write_file`/`edit`, `run_typescript`, `agents.spawn`, `ask_user_question`, and the `browser` plugin. Python dependencies are installed via `bash` (pip). Support files (LICENSE.txt) live in this skill's directory.

# Anthropic Brand Styling

## Overview

To access Anthropic's official brand identity and style resources, use this skill.

**Keywords**: branding, corporate identity, visual identity, post-processing, styling, brand colors, typography, Anthropic brand, visual formatting, visual design

## Brand Guidelines

### Colors

**Main Colors:**

- Dark: `#141413` - Primary text and dark backgrounds
- Light: `#faf9f5` - Light backgrounds and text on dark
- Mid Gray: `#b0aea5` - Secondary elements
- Light Gray: `#e8e6dc` - Subtle backgrounds

**Accent Colors:**

- Orange: `#d97757` - Primary accent
- Blue: `#6a9bcc` - Secondary accent
- Green: `#788c5d` - Tertiary accent

### Typography

- **Headings**: Poppins (with Arial fallback)
- **Body Text**: Lora (with Georgia fallback)
- **Note**: Poppins and Lora give the best results; if they are not installed on your system, install or download them first (see Font Management below)

## Features

### Smart Font Application

- Applies Poppins font to headings (24pt and larger)
- Applies Lora font to body text
- Automatically falls back to Arial/Georgia if custom fonts unavailable
- Preserves readability across all systems

### Text Styling

- Headings (24pt+): Poppins font
- Body text: Lora font
- Smart color selection based on background
- Preserves text hierarchy and formatting

### Shape and Accent Colors

- Non-text shapes use accent colors
- Cycles through orange, blue, and green accents
- Maintains visual interest while staying on-brand

## Technical Details

### Font Management

- Uses system-installed Poppins and Lora fonts when available
- Provides automatic fallback to Arial (headings) and Georgia (body)
- No automatic font installation - if Poppins/Lora are missing, install them (e.g. download from Google Fonts) or rely on the fallbacks
- For best results, install Poppins and Lora fonts on your system first

### Color Application

- Uses RGB color values for precise brand matching
- Applied via python-pptx's RGBColor class
- Maintains color fidelity across different systems

## Style de travail (code mode)

Mono-tâche : générer le script de styling (python-pptx / pip via `bash`) et ne retourner que le résultat compact (fichier produit, couleurs appliquées) — aucun dump intermédiaire dans la conversation.
