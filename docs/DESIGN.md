# AWI Design System — "Slate & Mist Command Centre"

Mood: a premium industrial command centre. Dark graphite/slate surfaces like anodised metal,
smoky translucent glass panels, muted blue-mist accents for data and motion, restrained red/amber only for severity.
No neon, no glow decoration. The one memorable element: the glass ops panels over deep slate.

## Color tokens
- bg #0C0F14 (app background, never pure black)
- surface #141922 (panels), surfaceHi #1B2230 (raised/hover)
- hairline white 8%, glassFill white 5%, glassBorder white 10%
- mist #7FA3C4 accent (active states, data, links, ~10%), mistBright #A8C6E0 emphasis/focus, mistDim #4E6A85 quiet
- ink #EEF2F6 primary text, inkSoft #98A4B3 secondary, inkFaint #5D6B7C muted
- critical #C05B5B, warning #C9973F, positive #6FA98C (severity only)

## Typography
One family (Inter/system), tabular figures for all numbers.
Scale: 11 labels (letterSpacing .8, sentence case) / 13 body-sm / 15 body / 20 section / 30 page title.
Headings 600, body 400, data 500. No uppercase shouting, no italic emphasis.

## Space & shape
4px grid. Card padding 20, page padding 24 (16 phones). Radii: control 8, card 14, sheet 20.
Glass cards: glassFill + blur 18 + 1px white-10% border.

## Motion
fast 150 / base 250 / slow 400 ms. easeOutCubic entrances, easeInOut transitions.
Pages: fade + 12px slide. Stagger 60ms. Press scale .97. Reduced-motion collapses all durations.
Motion communicates state changes (approvals, status), never decorates.

## Components
GlassCard, StatusChip (severity dot + label), StatTile (tabular number + label + trend),
Buttons (filled = mist 12% bg + mistBright text; primary = mistBright bg + bg text),
charts with muted grid, mist series, one accent per chart.
