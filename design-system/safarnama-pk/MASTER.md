# SafarNama PK - Design System (Liquid Glass & Luxury Alpine)
Generated with UI/UX Pro Max Intelligence System

## 1. Design Direction & Mood
- **Style Priority:** Liquid Glass & Luxury Alpine
- **Aesthetic:** Translucent optical glassmorphism, deep midnight navy (`#1E3A8A`), warm Himalayan gold accents (`#D4AF37`), alpine glacier blues, and verified mountain emerald.
- **Keywords:** optical glass, translucency, lensing, depth, luxury mountain hospitality, crisp contrast, refined typography, tactile micro-interactions.
- **Product Category:** Domestic Tour & Travel Ecosystem, Destination Directory, Road Trip Planner & Stay Booking.
- **Pattern:** Storytelling-Driven + Hero-Centric Discovery + Bento-Style Utility.

---

## 2. Color Palette (WCAG 2.1 AA/AAA Compliant)

| Role | Token | Hex / Value | Description |
|---|---|---|---|
| Primary Brand | `--pk-primary` | `#1E3A8A` | Deep Midnight Alpine Navy |
| Primary Hover | `--pk-primary-hover` | `#172554` | Darker Navy |
| Primary Light | `--pk-primary-light` | `#3B82F6` | Royal Alpine Blue |
| Primary Subtle | `--pk-primary-subtle` | `#EFF6FF` | Soft Blue-tinted canvas |
| Primary Border | `--pk-primary-border` | `#BFDBFE` | Translucent blue border |
| Accent / Gold | `--pk-accent` | `#D4AF37` | Warm Himalayan Gold |
| Accent Hover | `--pk-accent-hover` | `#B45309` | Deep Amber Gold |
| Accent Subtle | `--pk-accent-subtle` | `#FEF3C7` | Warm Gold Tint |
| Accent Border | `--pk-accent-border` | `#FDE68A` | Delicate Gold Border |
| Secondary Sky | `--pk-secondary` | `#0284C7` | Glacier Ice Sky Blue |
| Success / Nature | `--pk-success` | `#059669` | Pakistan Mountain Emerald |
| Warning | `--pk-warning` | `#D97706` | Caution Amber |
| Danger | `--pk-danger` | `#DC2626` | Highway Closure Red |
| Canvas Light | `--bg-page` | `#F4F7FB` | Frosted Crystal Alpine Base |
| Canvas Dark | `--bg-page` (dark) | `#070D18` | Midnight Karakoram Base |
| Text Primary | `--text-primary` | `#0A1128` | High-contrast Midnight Slate |
| Text Secondary | `--text-secondary` | `#334155` | Slate Grey (4.5:1+ contrast) |
| Text Muted | `--text-muted` | `#64748B` | Subtle Subtitle Grey |

---

## 3. Liquid Glass Materials & Optics

```css
:root {
  /* Liquid Glass Surfaces */
  --glass-bg: rgba(255, 255, 255, 0.78);
  --glass-bg-hover: rgba(255, 255, 255, 0.92);
  --glass-bg-elevated: rgba(255, 255, 255, 0.88);
  --glass-bg-solid: rgba(255, 255, 255, 0.98);
  --glass-input: rgba(255, 255, 255, 0.9);

  /* Glass Optics & Inset Highlights */
  --backdrop-blur: blur(18px) saturate(180%);
  --backdrop-blur-sm: blur(10px) saturate(160%);
  --backdrop-blur-lg: blur(28px) saturate(200%);
  --glass-specular: inset 0 1px 0 rgba(255, 255, 255, 0.9), inset 0 -1px 0 rgba(30, 58, 138, 0.04);
  --glass-border: rgba(30, 58, 138, 0.09);
  --glass-border-light: rgba(255, 255, 255, 0.75);
  --glass-border-gold: rgba(212, 175, 55, 0.35);

  /* Liquid Elevation Shadows */
  --shadow-liquid-xs: 0 1px 3px rgba(15, 32, 66, 0.05);
  --shadow-liquid-sm: 0 3px 8px rgba(15, 32, 66, 0.06);
  --shadow-liquid-md: 0 10px 28px -4px rgba(15, 32, 66, 0.08), 0 2px 6px rgba(15, 32, 66, 0.03);
  --shadow-liquid-lg: 0 20px 42px -8px rgba(15, 32, 66, 0.12), 0 4px 12px rgba(15, 32, 66, 0.04);
  --shadow-gold-glow: 0 8px 24px rgba(212, 175, 55, 0.25);
  --shadow-navy-glow: 0 8px 24px rgba(30, 58, 138, 0.22);
}
```

---

## 4. Typography Pairing
- **Headings:** `'Outfit'`, -apple-system, sans-serif (Weights: 600, 700, 800)
- **Body:** `'Plus Jakarta Sans'`, -apple-system, sans-serif (Weights: 400, 500, 600)
- **Data / Metrics / Currency:** `'JetBrains Mono'`, monospace

---

## 5. UX & Accessibility Guardrails
- [x] Text contrast minimum 4.5:1 for body and 3:1 for large headings
- [x] All interactive targets >= 44x44px
- [x] Keyboard focus ring visible with `--border-focus` and 3px gold/navy aura
- [x] Reduced motion query `@media (prefers-reduced-motion: reduce)` respected
- [x] No emoji icons; clean FontAwesome / SVG iconography

