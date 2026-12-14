---
name: brand-guidelines-vibe
description: Applies TheSkell brand colors and typography (placeholder palette - remplacer par les valeurs officielles) to any sort of artifact that may benefit from having TheSkell's look-and-feel. Use it when brand colors or style guidelines, visual formatting, or company design standards apply. - converti pour Vibe depuis anthropics/skills @ 8a1541c (Apache-2.0).
license: Complete terms in LICENSE.txt
---

# TheSkell Brand Styling

## Overview

To access TheSkell's brand identity and style resources, use this skill.

**Keywords**: branding, corporate identity, visual identity, post-processing, styling, brand colors, typography, TheSkell brand, visual formatting, visual design

## Brand Guidelines

### Colors

**Main Colors:**

- Dark: THESKELL_DARK - placeholder, valeur officielle TheSkell (primary text / dark backgrounds)
- Light: THESKELL_LIGHT - placeholder (light backgrounds, text on dark)
- Mid Gray: THESKELL_MID_GRAY - placeholder (secondary elements)
- Light Gray: THESKELL_LIGHT_GRAY - placeholder (subtle backgrounds)

**Accent Colors:**

- Orange: THESKELL_ACCENT_PRIMARY - placeholder (primary accent)
- Blue: THESKELL_ACCENT_SECONDARY - placeholder (secondary accent)
- Green: THESKELL_ACCENT_TERTIARY - placeholder (tertiary accent)

### Typography

- **Headings**: Poppins (with Arial fallback)
- **Body Text**: Lora (with Georgia fallback)
- **Note**: Fonts should be pre-installed in your environment for best results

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
- No font installation required - works with existing system fonts
- For best results, pre-install Poppins and Lora fonts in your environment

### Color Application

- Uses RGB color values for precise brand matching
- Applied via the document tooling in use (RGB values)
- Maintains color fidelity across different systems
