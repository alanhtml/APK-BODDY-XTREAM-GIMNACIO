---
name: NEON FIT
colors:
  surface: '#0c1609'
  surface-dim: '#0c1609'
  surface-bright: '#323c2d'
  surface-container-lowest: '#071105'
  surface-container-low: '#141e11'
  surface-container: '#182214'
  surface-container-high: '#222d1e'
  surface-container-highest: '#2d3828'
  on-surface: '#dae6d0'
  on-surface-variant: '#baccb0'
  inverse-surface: '#dae6d0'
  inverse-on-surface: '#293324'
  outline: '#85967c'
  outline-variant: '#3c4b35'
  surface-tint: '#2ae500'
  primary: '#efffe3'
  on-primary: '#053900'
  primary-container: '#39ff14'
  on-primary-container: '#107100'
  inverse-primary: '#106e00'
  secondary: '#c8c6c5'
  on-secondary: '#313030'
  secondary-container: '#474746'
  on-secondary-container: '#b7b5b4'
  tertiary: '#fcf9f9'
  on-tertiary: '#303030'
  tertiary-container: '#dfdddc'
  on-tertiary-container: '#626161'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#79ff5b'
  primary-fixed-dim: '#2ae500'
  on-primary-fixed: '#022100'
  on-primary-fixed-variant: '#095300'
  secondary-fixed: '#e5e2e1'
  secondary-fixed-dim: '#c8c6c5'
  on-secondary-fixed: '#1c1b1b'
  on-secondary-fixed-variant: '#474746'
  tertiary-fixed: '#e4e2e1'
  tertiary-fixed-dim: '#c8c6c6'
  on-tertiary-fixed: '#1b1c1c'
  on-tertiary-fixed-variant: '#474747'
  background: '#0c1609'
  on-background: '#dae6d0'
  surface-variant: '#2d3828'
typography:
  display-lg:
    fontFamily: Montserrat
    fontSize: 48px
    fontWeight: '900'
    lineHeight: '1.1'
    letterSpacing: -0.04em
  headline-lg:
    fontFamily: Montserrat
    fontSize: 32px
    fontWeight: '800'
    lineHeight: '1.2'
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Montserrat
    fontSize: 28px
    fontWeight: '800'
    lineHeight: '1.2'
  headline-md:
    fontFamily: Montserrat
    fontSize: 24px
    fontWeight: '700'
    lineHeight: '1.3'
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: '1.6'
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: '1.5'
  label-caps:
    fontFamily: Space Grotesk
    fontSize: 12px
    fontWeight: '700'
    lineHeight: '1'
    letterSpacing: 0.1em
  data-point:
    fontFamily: Space Grotesk
    fontSize: 20px
    fontWeight: '700'
    lineHeight: '1'
    letterSpacing: -0.01em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  unit: 8px
  container-margin: 20px
  gutter: 16px
  stack-sm: 4px
  stack-md: 12px
  stack-lg: 24px
  section-gap: 40px
---

## Brand & Style

This design system embodies an aggressive, high-octane fitness aesthetic designed for peak performance tracking. The brand personality is intense, precise, and unapologetically digital, catering to athletes who demand a "no-excuses" interface. 

The visual style is a fusion of **High-Contrast Bold** and **Cyber-Minimalism**. It utilizes a "total black" environment to eliminate distractions, allowing high-intensity neon accents to guide the user's eye toward critical performance data and primary actions. The emotional response should be one of urgency and focus—mimicking the atmosphere of a high-end, underground strength lab.

## Colors

The palette is anchored by **Deep Obsidian Black (#000000)**, ensuring an absolute true-black base for OLED displays. **Electric Neon Green (#39FF14)** serves as the "Ignition" color—used exclusively for primary call-to-actions, active progress indicators, and success states.

**Dark Slate Grays** are used for structural depth:
- **Level 1 (#1A1A1A):** Secondary containers and cards.
- **Level 2 (#2D2D2D):** Input fields, borders, and elevated interactive surfaces.

Functional accents like "Danger" or "Max Heart Rate" zones should utilize a high-saturation Red, while "Caution" states utilize a sharp Yellow, maintaining the high-contrast neon theme.

## Typography

The typography system is designed for instant legibility during high-movement activities. 

- **Headlines:** Montserrat in Heavy/Black weights provides an aggressive, architectural feel. 
- **Body:** Inter ensures maximum readability for workout descriptions and management logs.
- **Data & Labels:** Space Grotesk is introduced for numeric data points and "over-eyebrow" labels to provide a technical, futuristic edge. 

All headlines should favor tight letter-spacing to emphasize the "compact and strong" nature of the design system.

## Layout & Spacing

This design system utilizes a **strict 8px grid** to maintain mathematical precision. The layout is primarily a fluid-width single column for mobile workout tracking, transitioning to a 12-column grid for desktop management dashboards.

- **Margins:** 20px on mobile to maximize horizontal real estate for data tables.
- **Gutters:** 16px constant between cards to create clear separation without wasting space.
- **Rhythm:** Use "Stack" spacing for vertical relationships—elements within a card use `stack-md`, while major dashboard sections use `section-gap`.

## Elevation & Depth

Elevation is achieved through **Tonal Layering** and **Luminescent Glows** rather than traditional shadows.

1.  **Base:** #000000 (The void).
2.  **Surface:** #1A1A1A (Cards and navigation bars).
3.  **Accent:** High-contrast borders (1px) using #2D2D2D to define boundaries.

To create the "Premium Fitness" feel, primary active elements (like the current exercise card) should feature a subtle **Outer Glow** using a 15-20px blur of the Primary Accent color at low opacity. This makes the active workout component appear as if it is "powered on."

## Shapes

The shape language is **Soft-Industrial**. We avoid fully rounded "pill" shapes for standard buttons to maintain a more aggressive, athletic stance. 

- **Buttons & Cards:** Use a 4px (0.25rem) radius for a sharp, precise look.
- **Selection Controls:** Checkboxes and radio buttons should remain square or slightly rounded to feel like "toggles" on a piece of gym equipment.
- **Graphs:** Data lines should be sharp with no smoothing to emphasize raw performance metrics.

## Components

### Buttons
- **Primary:** Background #39FF14, Text #000000, 4px border radius. Apply a subtle neon drop-shadow on hover/active states.
- **Secondary:** Border 1px #39FF14, Text #39FF14, No background.

### Cards
- Background: #1A1A1A. 
- Border: 1px solid #2D2D2D. 
- Padding: 20px. 
- Content: Headlines in Montserrat, metrics in Space Grotesk.

### Inputs
- Background: #000000. 
- Border: 1px solid #2D2D2D. 
- Focus State: Border changes to #39FF14 with a faint green inner-glow.

### Workout Tracker (Specialty Component)
- **Timer:** Display-lg typography, #39FF14.
- **Rep Counter:** High-contrast #FFFFFF against #1A1A1A container.
- **Progress Bar:** 4px height, background #2D2D2D, fill #39FF14 with a leading "spark" glow effect.

### Chips/Tags
- Small, uppercase labels using Space Grotesk. Background #2D2D2D, Text #FFFFFF. Used for muscle groups (e.g., "CHEST", "HYPERTROPHY").