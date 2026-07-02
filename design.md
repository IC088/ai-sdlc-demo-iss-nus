# Snip Design System

Inspired by the visual language of dark, minimal AI product UIs (deep background,
warm gradient glow, generous whitespace, pill inputs, rounded cards).

---

## Color Tokens

| Token              | Value         | Usage                                      |
|--------------------|---------------|--------------------------------------------|
| `--bg`             | `#0a0a0a`     | Page background                            |
| `--surface`        | `#141414`     | Card / input surface                       |
| `--surface-raised` | `#1c1c1c`     | Hover state, table header                  |
| `--border`         | `#2a2a2a`     | Subtle borders                             |
| `--border-glow`    | `#ff6b3520`   | Glowing border accent (8% coral)           |
| `--text`           | `#f0ece8`     | Primary text (warm off-white)              |
| `--muted`          | `#7a7370`     | Subheadings, placeholders, meta            |
| `--accent`         | `#ff6b35`     | Coral primary accent                       |
| `--accent-2`       | `#ff3e7f`     | Pink secondary (gradient end)              |
| `--success-bg`     | `#0d1f14`     | Success notice background                  |
| `--success-border` | `#1a4a2a`     | Success notice border                      |
| `--error-bg`       | `#1f0d0d`     | Error notice background                    |
| `--error-border`   | `#4a1a1a`     | Error notice border                        |

## Gradient

```css
/* Hero glow — radial behind the headline, coral fading to transparent */
--glow: radial-gradient(ellipse 80% 50% at 50% -10%,
          rgba(255,107,53,.28) 0%,
          rgba(255,62,127,.10) 45%,
          transparent 75%);

/* Button / badge fill */
--accent-gradient: linear-gradient(135deg, #ff6b35 0%, #ff3e7f 100%);
```

## Typography

```css
--font: 'Inter', system-ui, -apple-system, sans-serif;

/* Scale */
--text-hero:   clamp(2rem, 5vw, 3.25rem);  /* page title         */
--text-sub:    1.05rem;                      /* subtitle / tagline */
--text-base:   0.95rem;                      /* body               */
--text-sm:     0.82rem;                      /* meta, table cells  */

font-weight hero:   700
font-weight sub:    400
letter-spacing hero: -0.03em
```

## Spacing

```
--space-xs:  0.35rem
--space-sm:  0.65rem
--space-md:  1.1rem
--space-lg:  2rem
--space-xl:  3.5rem
```

## Shape

```
--radius-pill:  9999px   /* input, primary button          */
--radius-card:  16px     /* cards, table wrapper           */
--radius-sm:    8px      /* inline notices                 */
```

## Shadows & Glow

```css
--shadow-card:  0 1px 3px rgba(0,0,0,.5), 0 0 0 1px var(--border);
--shadow-glow:  0 0 32px rgba(255,107,53,.18), 0 0 0 1px var(--border-glow);
--shadow-btn:   0 4px 20px rgba(255,107,53,.35);
```

---

## Element Mapping

| Snip element         | Design role                                                  |
|----------------------|--------------------------------------------------------------|
| `<h1>✂️ Snip`        | Hero headline — `--text-hero`, centered, `--text` color      |
| Tagline (new)        | Muted subline below hero — `--text-sub`, `--muted`           |
| URL `<form>`         | Chat-style pill input centered in hero glow zone             |
| `<input[type=text]>` | Full-width pill, `--surface`, warm border, glow on focus     |
| Shorten `<button>`   | Attached pill button, `--accent-gradient`, `--shadow-btn`    |
| Success notice       | Rounded card, `--success-bg` / `--success-border`            |
| Error notice         | Rounded card, `--error-bg` / `--error-border`, accent-2 text |
| Links `<table>`      | `--surface` card, `--radius-card`, `--shadow-card`           |
| Table header row     | `--surface-raised`, `--muted` text, `--text-sm`              |
| Table data rows      | Hover → `--surface-raised`, `--text-sm`                      |
