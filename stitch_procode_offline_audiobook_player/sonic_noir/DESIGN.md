---
name: Sonic Noir
colors:
  surface: '#131313'
  surface-dim: '#131313'
  surface-bright: '#393939'
  surface-container-lowest: '#0e0e0e'
  surface-container-low: '#1c1b1b'
  surface-container: '#201f1f'
  surface-container-high: '#2a2a2a'
  surface-container-highest: '#353534'
  on-surface: '#e5e2e1'
  on-surface-variant: '#cbc3d7'
  inverse-surface: '#e5e2e1'
  inverse-on-surface: '#313030'
  outline: '#958ea0'
  outline-variant: '#494454'
  surface-tint: '#d0bcff'
  primary: '#d0bcff'
  on-primary: '#3c0091'
  primary-container: '#a078ff'
  on-primary-container: '#340080'
  inverse-primary: '#6d3bd7'
  secondary: '#ffb95f'
  on-secondary: '#472a00'
  secondary-container: '#ee9800'
  on-secondary-container: '#5b3800'
  tertiary: '#ffb869'
  on-tertiary: '#482900'
  tertiary-container: '#ca801e'
  on-tertiary-container: '#3f2300'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#e9ddff'
  primary-fixed-dim: '#d0bcff'
  on-primary-fixed: '#23005c'
  on-primary-fixed-variant: '#5516be'
  secondary-fixed: '#ffddb8'
  secondary-fixed-dim: '#ffb95f'
  on-secondary-fixed: '#2a1700'
  on-secondary-fixed-variant: '#653e00'
  tertiary-fixed: '#ffdcbb'
  tertiary-fixed-dim: '#ffb869'
  on-tertiary-fixed: '#2c1700'
  on-tertiary-fixed-variant: '#673d00'
  background: '#131313'
  on-background: '#e5e2e1'
  surface-variant: '#353534'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  title-md:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '500'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  container-margin: 24px
  gutter: 16px
  stack-sm: 8px
  stack-md: 16px
  stack-lg: 32px
  section-gap: 48px
---

## Brand & Style

The design system is engineered for a premium, high-fidelity audiobook experience. It targets a discerning audience that values deep focus and intellectual immersion. The brand personality is sophisticated, quiet, and technologically advanced, aiming to disappear into the background to let the narrative take center stage.

The aesthetic follows a **Modern Minimalist** approach with **Glassmorphic** accents. It utilizes high-contrast typography against deep, obsidian-like surfaces to reduce eye strain during long listening sessions. The emotional response should be one of "digital sanctuary"—a calm, dark environment that feels both expensive and highly functional. Visual interest is generated through light—subtle glows, translucent materials, and vibrant accent points—rather than complex textures or heavy ornamentation.

## Colors

The palette is built on a foundation of "True Dark" values to maximize OLED efficiency and visual depth.

- **Primary (Electric Violet):** Used sparingly for critical interactive states, active playback indicators, and brand moments. It represents the "energy" of the story.
- **Secondary (Amber):** Reserved for secondary highlights, such as book ratings, curated "Editor's Choice" badges, or progress milestones.
- **Neutrals:**
    - `Base`: #121212 for the lowest level background.
    - `Surface`: #1E1E1E for primary containers and cards.
    - `Overlay`: Translucent whites (5-10% opacity) for glassmorphic effects.
- **Feedback:** Use standard semantic colors (Red for errors, Green for downloads complete) but muted to match the dark aesthetic.

## Typography

This design system utilizes **Inter** across all roles to maintain a clean, systematic feel. 

- **Hierarchy:** Large display sizes are used for book titles in the "Now Playing" view to create a focal point. 
- **Readability:** Body text uses a slightly increased line height (1.5x) to ensure descriptions and chapter lists are legible against the dark background.
- **Labels:** Small labels and metadata (e.g., file size, duration) are set in uppercase with increased letter spacing to provide a "technical" and organized look.
- **Scaling:** On mobile, headline sizes are aggressively reduced to ensure book titles do not wrap awkwardly.

## Layout & Spacing

The layout philosophy prioritizes **Generous Whitespace** (or "Darkspace") to create an airy, premium feel despite the dark palette.

- **Grid:** A 12-column fluid grid is used for desktop/tablet, collapsing to a single column on mobile.
- **Safe Areas:** A minimum 24px margin is maintained on mobile devices to prevent content from feeling cramped.
- **Rhythm:** A base-8 spacing scale is enforced. Components are separated by `stack-lg` (32px) to define distinct content blocks. 
- **Content Flow:** Vertical scrolling is primary for library browsing, while the "Now Playing" screen is a fixed-height immersive view that adapts to the viewport.

## Elevation & Depth

Depth in this design system is created through **Luminance and Blur** rather than traditional black shadows.

- **Z-0 (Base):** Deep Charcoal (#121212).
- **Z-1 (Cards/Lists):** Rich Slate (#1E1E1E) with a subtle 1px border of 10% white to define edges.
- **Z-2 (Modals/Overlays):** Glassmorphism. Use a background blur (20px - 40px) with a semi-transparent fill (White 5%).
- **Interactive Depth:** When a card is hovered or active, apply a subtle "inner glow" using the Primary color at 10% opacity and a soft outer glow (drop shadow: 0 8px 24px, color: Primary, opacity: 15%).

## Shapes

The shape language is consistently **Rounded**. 

- **Standard Elements:** Buttons, input fields, and small cards use a 0.5rem (8px) radius.
- **Large Elements:** Album art and major container cards use a 1.5rem (24px) radius to feel modern and friendly.
- **Icons:** Use a 2px stroke weight with rounded caps and joins to match the soft-geometric theme of the typography.

## Components

- **Buttons:** Primary buttons are solid Electric Violet with white text. Secondary buttons are outlined with a subtle 10% white border. All buttons utilize a subtle transition on hover, increasing the outer glow.
- **Glassmorphic Cards:** Used for the "Now Playing" dashboard and mini-player. These cards must have a `backdrop-filter: blur(20px)` and a thin, light-colored stroke to separate them from the background.
- **Playback Controls:** The Play/Pause button is the largest interactive element, often featuring a soft glow in the Primary color. Progress bars use the Primary color for the "filled" state and a 20% white for the "track."
- **Input Fields:** Search bars are pill-shaped with a glassmorphic background and an inset search icon. Text should be secondary neutral until focused.
- **Chips:** Used for genres or narrator tags. These are small, dark-grey capsules with low-contrast borders and `label-sm` typography.
- **Lists:** Library items are separated by generous padding rather than physical lines, using subtle background shifts on hover to indicate interactivity.