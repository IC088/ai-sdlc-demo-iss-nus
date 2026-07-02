# Snip Design System

Dark, minimal UI — deep background, warm coral/pink gradient glow, generous whitespace, pill inputs, rounded cards.

## Color Tokens
| Token | Value | Usage |
|---|---|---|
| `--bg` | `#0a0a0a` | Page background |
| `--surface` | `#141414` | Card / input surface |
| `--surface-raised` | `#1c1c1c` | Hover, table header |
| `--border` | `#2a2a2a` | Subtle borders |
| `--text` | `#f0ece8` | Primary text |
| `--muted` | `#7a7370` | Subheadings, meta |
| `--accent` | `#ff6b35` | Coral primary |
| `--accent-2` | `#ff3e7f` | Pink secondary |

## Gradients
- **Glow**: `radial-gradient(ellipse 80% 50% at 50% -10%, rgba(255,107,53,.28), rgba(255,62,127,.10), transparent)`
- **Button**: `linear-gradient(135deg, #ff6b35, #ff3e7f)`

## Typography
- Font: `'Inter', system-ui, sans-serif`
- Hero: `clamp(2rem, 5vw, 3.25rem)`, weight 700, tracking `-0.03em`
- Sub: `1.05rem`, muted color
- Base: `0.95rem` | Small: `0.82rem`

## Shape & Shadow
- Pill: `9999px` | Card: `16px` | Small: `8px`
- Card shadow: `0 1px 3px rgba(0,0,0,.5), 0 0 0 1px var(--border)`
- Glow shadow: `0 0 32px rgba(255,107,53,.18), 0 0 0 1px var(--border-glow)`

## Element Mapping
| Element | Role |
|---|---|
| `<h1>` | Hero headline, centered |
| Tagline | Muted subline |
| URL `<form>` | Pill input, centerpiece |
| Submit button | Gradient pill, attached to input |
| Success notice | Green-tinted card |
| Error notice | Red-tinted card |
| Links table | Surface card with rounded corners |
