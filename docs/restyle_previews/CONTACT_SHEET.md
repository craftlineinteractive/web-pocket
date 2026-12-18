# B4 Restyle Preview Contact Sheet

All candidate previews were captured on the same emulator (`Pixel_6_Pro`,
1440x3120 @ 560 dpi, Android emulator, release APK) with the restyled
shared widgets from commits 1-7. The only difference between folders is the
palette selected with `--dart-define=APP_PALETTE=candidate_a|b|c`; the app
default stays `AppPalette.active = AppPaletteId.current` (olive/sand).

Each folder holds 10 PNGs: S01 Home, S03 Collections, S05 Content Details,
S06 Save Content, S10 Subscription, each in `light` and `dark`.

| Folder | Palette | Primary (light / dark) | Neutrals |
| --- | --- | --- | --- |
| `baseline/` | Current olive / sand (18 views, pre-restyle) | `#687747` / `#B7C38C` | green-tinted warm gray |
| `candidate_a/` | A - indigo / violet | `#4F46E5` / `#B4B0FF` | neutral cool gray, dark `#111114` |
| `candidate_b/` | B - iOS-style blue | `#0066CC` / `#6CB4FF` | neutral cool gray, dark `#0E0E10` |
| `candidate_c/` | C - warm coral / terracotta | `#B5432A` / `#FFB4A1` | warm neutral, dark `#12100F` |

## Candidate A - indigo / violet (`candidate_a/`)

- `candidate_a/s01_light.png` - Home, light. Violet Save button, soft indigo
  selected chip, neutral `#F8F8FA` background, teal/violet/indigo badges.
- `candidate_a/s01_dark.png` - Home, dark. Near-black `#111114` background,
  `#1A1A20` elevated tiles, lavender primary.
- `candidate_a/s03_light.png` - Collections, light. Violet FAB-like Create
  Collection button, indigo selected view segment.
- `candidate_a/s03_dark.png` - Collections, dark. Lavender button with dark
  label, elevated dark cards, distinct folder tint.
- `candidate_a/s05_light.png` - Content Details, light. Violet action row
  (Open Original), violet link and star.
- `candidate_a/s05_dark.png` - Content Details, dark. Lavender primary, dark
  hero panel, violet star button.
- `candidate_a/s06_light.png` - Save Content, light. Violet selected type
  segment, indigo Paste chip, mirror of the baseline fields.
- `candidate_a/s06_dark.png` - Save Content, dark. Dark input wells, lavender
  selected segment.
- `candidate_a/s10_light.png` - Subscription, light. Indigo POPULAR pill,
  indigo plan border and Continue button.
- `candidate_a/s10_dark.png` - Subscription, dark. Fully dark page, lavender
  Continue button, dark-yearly card outlined in lavender.

## Candidate B - iOS-style blue (`candidate_b/`)

- `candidate_b/s01_light.png` - Home, light. Blue Save button, blue selected
  chip, neutral gray background, teal/violet/blue badges.
- `candidate_b/s01_dark.png` - Home, dark. Near-black `#0E0E10` background,
  `#17171A` tiles, sky-blue primary.
- `candidate_b/s03_light.png` - Collections, light. Blue Create Collection
  button, blue view segment, blue folder collection tint.
- `candidate_b/s03_dark.png` - Collections, dark. Sky-blue button, dark
  elevated surfaces.
- `candidate_b/s05_light.png` - Content Details, light. Blue Open Original
  action, blue link and star.
- `candidate_b/s05_dark.png` - Content Details, dark. Sky-blue primary on
  dark hero, dark surfaces.
- `candidate_b/s06_light.png` - Save Content, light. Blue selected segment,
  blue Paste chip.
- `candidate_b/s06_dark.png` - Save Content, dark. Dark wells with blue
  accent and light-blue labels.
- `candidate_b/s10_light.png` - Subscription, light. Blue POPULAR pill, blue
  plan border, blue Continue button.
- `candidate_b/s10_dark.png` - Subscription, dark. Near-black page, sky-blue
  Continue button and Restore Purchases link.

## Candidate C - warm coral / terracotta (`candidate_c/`)

- `candidate_c/s01_light.png` - Home, light. Terracotta Save button, warm
  `#FAF8F6` background, teal/violet/terracotta badges.
- `candidate_c/s01_dark.png` - Home, dark. Warm near-black `#12100F`,
  `#1C1817` tiles, peach-coral primary.
- `candidate_c/s03_light.png` - Collections, light. Terracotta Create
  Collection button, terracotta view segment and folder tint.
- `candidate_c/s03_dark.png` - Collections, dark. Peach button, warm dark
  cards.
- `candidate_c/s05_light.png` - Content Details, light. Terracotta Open
  Original and star.
- `candidate_c/s05_dark.png` - Content Details, dark. Peach primary on warm
  dark hero, warm dark panels.
- `candidate_c/s06_light.png` - Save Content, light. Terracotta selected
  segment and Paste chip.
- `candidate_c/s06_dark.png` - Save Content, dark. Warm dark wells with peach
  selected segment.
- `candidate_c/s10_light.png` - Subscription, light. Terracotta POPULAR pill,
  plan border and Continue button.
- `candidate_c/s10_dark.png` - Subscription, dark. Warm near-black page, peach
  Continue button.

## Contrast evidence

`contrast_report.txt` is the output of `contrast_check.py`, which reads the
Dart color sources directly. All three candidates pass every checked pair in
both themes (body/small text >= 4.5:1). The CURRENT light palette fails two
pairs that existed before B4: `textSecondary` on `background` 4.26 and
`primary` on `primaryContainer` 4.04.
