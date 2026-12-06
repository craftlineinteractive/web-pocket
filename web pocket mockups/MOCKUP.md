# Web Pocket - Mockup Specification

Source: Google Stitch export in `web pocket mockups/`. Every screen was opened as both
`code.html` (Tailwind/HTML) and `screen.png` (393x852 render). Exact hex values, font
sizes and spacings below are read from the HTML ([FROM HTML]); anything inferred from
the PNG only is marked [ESTIMATED]. Values that are absent are stated as "not specified".

# 1. Overview

**Web Pocket - Save & Organize** is a fully local, no-login, offline-first personal
digital library. It saves websites, social posts, videos, images, articles, notes and
custom items, and organizes them with collections, tags and favourites. A "Go Pro"
upgrade is presented as a Google Play subscription (S10), even though saving itself
requires no account.

- Screens in mockups: **10** (S01-S10)
- Mockup variants: **20** (each screen has a light and a dark PNG + HTML pair)
- Light/dark coverage: **10/10 pairs complete**, no missing variant
- Non-screen files: none (all 40 files are the 10 screens x 2 themes x {code.html, screen.png})
- Device frame: all screens are designed at **393 x 852** logical px
  (`<meta name="viewport" content="width=393, height=852">` in every HTML file)
- Typeface: **Inter** everywhere (400/500/600/700), icons are **Material Symbols Rounded**
- Design system: Material 3-ish, "quiet botanical" palette (olive green + warm sand on
  warm off-white). Rounded cards, thin 1px borders, very soft shadows.

# 2. Screen Inventory

| ID | Screen name | Light file | Dark file | Category |
|----|-------------|-----------|-----------|----------|
| S01 | Home - "Your Library" | `home_screen/light_theme/screen.png` (+`code.html`) | `home_screen/dark_theme/screen.png` (+`code.html`) | home |
| S02 | Saved - "Everything you've collected" | `saved_screen/light_theme/...` | `saved_screen/dark_theme/...` | library |
| S03 | Collections - "Organize everything your way" | `collection_screen/light_theme/...` | `collection_screen/dark_theme/...` | collections |
| S04 | Collection Details - "Reading List" | `collection_details/light_theme/...` | `collection_details/dark_theme/...` | collection detail |
| S05 | Content Details | `content_details/light_theme/...` | `content_details/dark_theme/...` | detail |
| S06 | Save New Content | `save_new_content/light_theme/...` | `save_new_content/dark_theme/...` | add-save |
| S07 | Search | `search_screen/light_theme/...` | `search_screen/dark_theme/...` | search |
| S08 | Create Collection (bottom sheet) | `create_collection/light_theme/...` | `create_collection/dark_theme/...` | collections (modal) |
| S09 | Settings | `settings_screen/light_theme/...` | `settings_screen/dark_theme/...` | settings |
| S10 | Subscription / "Go Pro" | `subscription_screen/light_theme/...` | `subscription_screen/dark_theme/...` | other (paywall) |

File naming inside each folder: `code.html`, `screen.png` (identical names in every folder).
Every pairing is unambiguous: `home_screen/light_theme` and `home_screen/dark_theme` belong
to the same screen.

Flags:
- No screen is missing a light or dark variant.
- No duplicate or ambiguous file names.
- `collection_screen` and `collection_details` are different screens (list of collections vs
  one collection's contents). Names are close but distinct.
- No file in the folder is anything other than a screen or its code/render.
- Metadata mismatch: `saved_screen/dark_theme/code.html` has the page title
  "Home Screen - Dark Theme" although it is the Saved screen. The render is the Saved
  screen, so treat it as S02 dark.

# 3. Global Design Tokens

All hex values are exact Tailwind config values or arbitrary-value classes in the HTML
([FROM HTML]). Both themes share every non-color token.

## 3.1 Color palette

| Role | Light | Dark |
|------|-------|------|
| primary (accent, active nav, primary button) | `#687747` | `#B7C38C` |
| primary hover (button) | `#5B693E` / `#56633A` | hover = `#a6b27d` / `#a6b478` (only in a few hovers) |
| on-primary (text on primary) | `#FFFFFF` (light) / `#465328` for the Go Pro chip text | `#171914` |
| primary container (chips, icon tiles) | `#E8ECD9` | `#3B442D` (also `#3B442D`/`#3B442D` for container-highest) |
| secondary accent (sand/brown; article & video tints) | `#9A7659` | `#D0A987` |
| background / scaffold | `#F7F6F0` | `#171914` |
| surface / card | `#FFFFFF` | `#20231D` |
| surface alt (inputs, icon tiles, subtle rows) | `#F0EFE7` | `#292D24` |
| surface lowest (modal / sheets) | `#FFFFFF` | `#12140F` (S06) / `#0D0F0C` (S10) / `#0E100C` (S09) |
| text primary | `#292B24` | `#F1F0E8` |
| text secondary | `#74766C` | `#B8B9AA` |
| text tertiary / placeholder | `#9B9C91` | `#898D7D` |
| border / outline | `#E5E4DA` | `#414638` |
| divider / hairline | `#EAE9E1` | `#34382D` |
| error / destructive | `#C65D55` | `#E77B71` |
| success | `#39845A` | `#75BC8A` |
| warning | `#B9853F` | `#E1B66E` |
| status bar text | `#74766C` | `#F1F0E8` |
| page behind device frame (desktop preview only) | `#EAE9E1` / `#ECEAE2` / `#e2e1d9` | same `#EAE9E1`/`#e2e1d9` family |

Chip colors (identical scheme, both themes use the same roles):
- Selected chip: `primary` background, `on-primary` text (light: `#687747` + white;
  dark: `#B7C38C` + `#171914`).
- Unselected chip: `surface` background, 1px `border`, `textSecondary` label
  (dark render visually leans on `surfaceContainer` `#3B442D` for the Search "All" chip only).
- Type badge on cards (e.g. "Article"): `surfaceAlt` background + `textSecondary` text
  (`#F0EFE7`/`#74766C`, dark `#292D24`/`#B8B9AA`).
- Tinted type badge variant (S01/S02 list): article = sand `#9A7659` on `#F0EFE7`; website,
  social, note = olive `#687747` on `#E8ECD9` (dark: `#B7C38C` on `#3B442D`,
  sand `#D0A987` on `#292D24`).
- No music/podcast/PDF chip exists in any screen.

Type icon tile colors per content type (from S02/S04 HTML):
- Article / Note: `#E8ECD9` tile, `#687747` icon (dark `#3B442D`/`#B7C38C`).
- Website / Video: `#F0EFE7` tile, `#9A7659` icon (dark `#292D24`/`#D0A987`).
- Social / Image: `#E8ECD9` tile, `#687747` icon in some screens, sand tile in others;
  the mockups are not consistent here (see section 9).

## 3.2 Typography

Family: **Inter** (fallback `-apple-system, BlinkMacSystemFont, sans-serif`),
`-webkit-font-smoothing: antialiased` ([FROM HTML]).

Named scale that exists verbatim in `save_new_content` (both themes) ([FROM HTML]):

| Style | Size / line height | Weight | Letter spacing |
|-------|--------------------|--------|----------------|
| display-lg | 32px / 40px | 700 | -0.5px |
| headline-lg | 26px / 34px | 600 | -0.3px |
| headline-md | 22px / 28px | 600 | -0.2px |
| headline-sm | 18px / 24px | 600 | 0 |
| body-lg | 16px / 24px | 400 | 0.15px |
| body-md | 14px / 20px | 400 | 0.15px |
| body-sm | 12px / 16px | 400 | 0.2px |
| label-lg | 14px / 20px | 500 | 0.1px |
| label-sm | 12px / 16px | 500 | 0.2px |

Actual sizes used in the screens (arbitrary values), per role:

| Role | Size | Weight | Notes |
|------|------|--------|-------|
| Screen title (S01, S02, S03, S09) | 26px | 600 (S09: 700) | `tracking-tight`, `leading-tight` |
| Screen title (S04, S06) | 20px | 700 | S04: `text-xl` bold; S06: 20px bold |
| Screen title (S08 sheet, S05 header) | 17px | 600/700 | S08 20px 700 in sheet body |
| Hero title (S10) | 24px (`text-2xl`) | 700 | centered |
| Subtitle under title | 12px-14px | 400 | `textSecondary` |
| Section heading | 16px (S01), 17px (S03), 14px 600 (S05 org card) | 600 | |
| Uppercase section label | 13px (S09), 11px (S06/S05 detail labels) | 600 | `tracking-wide`/`tracking-wider`, `textTertiary` |
| Card title | 14px (S01/S02/S04 list) | 500 (S04: 500, S05: 18px 700) | `truncate`, `leading-tight` |
| Body / description | 12px-14px | 400 | `leading-relaxed` |
| Chip label | 11px-12px | 500 | S07/S03 chips 12px |
| Meta line ("Saved 2 hours ago") | 11px | 400 | `textSecondary` |
| Button label | 12px-14px | 500/600 | |
| Nav label | 11px | 400, selected 600 | |
| Sheet / dialog title | 20px | 700 | |
| Status bar clock | 12px-14px | 600 | |

## 3.3 Spacing scale

[FROM HTML] `save_new_content` config: `margin: 1.25rem` (20px), `gutter: 1rem`,
`space-xs: 0.25rem`, `space-sm: 0.5rem`, `space-md: 1rem`, `space-lg: 1.5rem`,
`space-xl: 2rem`.

Observed usage (consistent across screens):
- Screen horizontal padding: **20px** (`px-5` / `px-margin`) on every scrolling screen.
- Content bottom padding above the bottom nav: **96-112px** (`pb-24` / `pb-28`), because
  the nav is 64-68px tall and floats above the content.
- Search field height: **46px** (S01/S02) or **48-50px** (S03/S07 48px, S06 50px).
- Button height: **48px** primary (S01, S06, S10 48px / `h-12`), 44px compact (S04 `h-11`,
  S05 `h-11`), 32px pills (`h-8`) for chips/nav pills.
- Card padding: **12px** (`p-3`, S01/S02 rows), **14px** (`p-3.5`, S03/S04 rows),
  **16px** (`p-4`, S05 card, S08 header).
- Row/list gap: **10px** (`space-y-2.5`) between saved rows; **12px** (`gap-3`) in
  2-column grids; **20px** (`space-y-5`) between page sections.
- Icon tile: **56px** (S01/S02 list, `w-14 h-14`), **48px** (S04 list, `w-12 h-12`),
  **40px** (S01 collections, S03 summary chips), **36px** (S09 rows), 32px (S06 select).
- Status bar: **44px** tall (`h-11`), 24px horizontal padding, clock left / signal wifi
  battery right, 16px icons.
- Bottom nav: **68px** tall (S01 `h-[68px]`, S03/S04 64px `h-16`), 4 equal tabs.

## 3.4 Corner radii

[FROM HTML] DS radius scale present in S06: `DEFAULT 0.25rem`, `lg 0.5rem`, `xl 0.75rem`,
`full 9999px`. Actual usage:
- Chips / pills: **8px** (`rounded-lg`) for filter chips; fully rounded (`rounded-full`)
  for the Go Pro button, plan "Popular" pill, status pill badges.
- Search fields: **12px** (`rounded-xl`) in S01/S02/S06, **16px** (`rounded-2xl`) in S03.
- Content rows / cards: **12px** (`rounded-xl`) S01/S02/S03/S04/S07, **16px** (`rounded-2xl`)
  for the S05 hero card and S09 grouped lists, **16px** (`rounded-2xl`) for the S10 benefit card.
- Icon tiles: 8px (`rounded-lg`) S01/S02, 12px (`rounded-xl`) S03/S04/S09, 16px for the
  S10 emblem.
- Primary buttons: **12px** (`rounded-xl`), S10 Continue uses 16px (`rounded-2xl`).
- Bottom sheet (S08): large top corners (~28px) [ESTIMATED] with a 40x4px drag handle,
  12px radius thumbnails.
- Device shell in S08/S10: 32-44px rounded corners (presentation only).
- Avatar/none: no avatars in any screen.

## 3.5 Elevation / shadows

- Card: `0 1px 3px 0 rgba(41,43,36,0.04), 0 1px 2px -1px rgba(41,43,36,0.03)` (S03 config);
  S01/S02 rows use `0 1px 3px rgba(0,0,0,0.02)`; S04 uses `0 1px 2px rgba(0,0,0,0.03)`.
- Search bar: `0 1px 2px rgba(0,0,0,0.03)`.
- Bottom nav: `0 -2px 8px rgba(0,0,0,0.03)` on S01/S02, and `0 -1px 0 0 #EAE9E1` (nav
  shadow token in S03).
- Contextual menu (S04): `shadow-xl`.
- Dark theme keeps the same 1px borders but shadows read as almost invisible; separation
  comes from surface steps (`#20231D` on `#171914`), not shadow.

## 3.6 Icon set and icon sizes

- Icon font: **Material Symbols Rounded**, default `FILL 0, wght 400, GRAD 0, opsz 24`;
  selected states use `FILL 1`.
- Icon sizes actually used: **11px** (type badge on thumbnails), **13-16px** (inline meta,
  chip icons, button icons), **18-20px** (search icon, overflow, trailing icons),
  **21-22px** (settings row icons, bottom nav), **24-28px** (type tile icons), 30px (S10
  emblem), `text-3xl` 30px empty state.
- Icons used (exact names): home, bookmark, folder, settings, workspace_premium,
  military_tech, search, tune, add_circle, add, link, chat_bubble / chat_bubble_outline,
  play_circle / play_arrow, image, description, article, more_horiz, more_vert, grid_view,
  view_list, format_list_bulleted, expand_more, keyboard_arrow_down, chevron_right,
  arrow_back, arrow_forward, cancel, close, check, done, content_paste, content_paste_go,
  open_in_new, share, star, edit, edit_note, delete, folder_delete, folder_off, preview,
  info, calendar_today, label, unfold_more, palette, cloud_upload, download,
  drive_file_move, hard_drive, mop, shield, verified_user, database, notifications,
  support_agent, chat, auto_awesome, auto_stories, lightbulb, smart_display, work,
  business_center, menu_book, language, public, photo_library, videocam, sticky_note_2,
  handyman, folder_managed, refresh (grid/list), signal_cellular_alt, wifi, battery_full,
  signal_cellular_4_bar, expand_less, unfold_less.
- Material `Icons.*` equivalents are acceptable in Flutter where the symbol is not in the
  Material Symbols font (e.g. `Icons.auto_awesome`, `Icons.public`, `Icons.play_circle_fill`).

## 3.7 Light vs dark differences beyond colors

1. **S03 Collections**: light has a sort dropdown ("Recently Updated") plus a grid/list
   toggle; dark replaces them with a `+ New` pill and a count badge (`8`) next to the
   "My Collections" heading, and the light-wide "Create Collection" button is gone.
2. **S03 cards**: light cards show title, description, and "schedule 2 hours ago"; dark cards
   use a two-tile cover with an item-count pill inside the cover and drop the description
   line for some cards. Some card copy changes ("Useful tools & materials." vs
   "Useful tools & materials.").
3. **S02 Saved**: the dark render adds a subtitle line ("Social Content", "Online Article",
   "Video Content", "Personal Note", "Image Collection") next to the logo/waveform icon on
   each row; the light render shows only title + type chip + "Saved ...". Dark row badges
   use filled icons (`play_arrow`, `photo_library`, `videocam`, `sticky_note_2`) where light
   uses `play_circle`, `image`, `article`, `description`.
4. **S04 Collection details**: dark contextual menu is an expanded, visible popover
   ("ITEM OPTIONS" removed in the dark HTML — dark header reads "Empty State Blueprint
   Reference", light reads "Empty State Reference Preview", icons `check` vs `done`).
5. **S08 Create Collection**: sheet height/content is the same; backdrop data differs
   (light backdrop: "18 articles / 12 visual notes / 9 links / 9 videos"; dark backdrop:
   "14 items / 22 items / 7 items / 5 items"), and the description field placeholder text
   differs ("Tokens, component specs, and pattern explorations." vs "Foundations, atomic
   styles, and interaction states"). Cancel button is outlined in dark, text-only in light
   (light Cancel is a text button in HTML).
6. **S09 Settings**: the Go Pro chip is wider in dark and the label wraps to two lines
   (`Go` / `Pro`) in the dark render; row subtitles are truncated with ellipsis in dark
   ("Choose how the applic...", "View and manage application s...") where light shows fuller
   copy ("Choose how the application looks."). Dark shows the bottom nav over the list
   (nav overlaps the last section) where light ends above it.
7. **S10 Subscription**: light is inside a rounded device shell with outer padding; dark
   is nearly full-bleed to the frame. No status bar in either theme.
8. **S07 Search**: identical structure in both themes; the dark "All" chip is a filled sage
   pill with dark text, light is filled olive with white text.
9. **S01 Home**: identical structure; icon emphasis shifts (selected chip and type tint
   colors are inverted). No layout differences.
10. Shadows/outlines: light relies on `#E5E4DA` borders + soft shadow; dark relies on
    `#414638` borders and surface steps; no gradients in either theme.

# 4. Shared Components

Every component below appears in at least two screens. Sizes are the values in the HTML.

### 4.1 Bottom navigation bar - `AppBottomNav` (S01, S02, S03, S04, S05, S06, S09)
- 4 tabs, equal width: **Home** (`home`), **Saved** (`bookmark`), **Collections**
  (`folder`), **Settings** (`settings`). There is no Search tab.
- Height **68px** (S01/S02/S06) or **64px** (S03/S04/S05/S09), surface background, 1px top
  divider (`#EAE9E1` light / `#34382D` dark), 20px horizontal padding (S01) or space-around.
- Label 11px; selected label weight 600 + primary color + filled icon; unselected 400 +
  `textSecondary`.
- S03/S05 variant adds a **pill behind the selected icon** (`w-12 h-7 rounded-full`,
  primaryContainer) with the label below; S01/S02/S06 only fill the icon + color the label.
- Fixed/overlaid above content; scrim-free. No FAB, no center action button.

### 4.2 Screen header - `AppScreenHeader`
- Two variants:
  1. **Title header** (S01, S02, S03, S09): 26px semibold title + 12px subtitle on the left,
     Go Pro chip on the right. S09 title is 700 weight.
  2. **Back header** (S04, S05, S06, S08, S10): 40px round back button (`arrow_back`,
     22px icon) + title/subtitle block, Go Pro chip at the top-right (S04/S05) or the
     "Restore Purchases" text button (S10).
- Optional status bar above it (S01, S02, S03, S09, S10 has none, S07 has none).
- Height: ~56px content row; 16-20px horizontal padding.

### 4.3 Go Pro / premium chip - `ProChip`
- Pill, height 32px, `rounded-full`, background `#E8ECD9`, 1px `#687747`/20 border,
  `workspace_premium` filled icon 16px (S09: 17px), label "Go Pro" 12-13px semibold.
- S03/S05 variant is 13px text, 1.5px vertical padding; S09 appears in the header.
- **Bug**: in the dark S09 render the label wraps to two lines ("Go" / "Pro"), so the
  component must be single-line with `maxLines: 1` and enough width.
- Tapping navigates to S10 (subscription).

### 4.4 Search field - `AppSearchField`
- Height 46px (S01/S02) / 48px (S03/S07), radius 12px (S01/S02) or 16px (S03) or 12px (S07),
  surface background, 1px border, leading `search` 20-22px, trailing `tune` 20px.
- Placeholder: "Search saved content..." (S01), "Search your saved content..." (S02),
  "Search collections..." (S03), "Search anything..." (S07).
- S07 variant has a clear `cancel` 18px button and a 1px vertical divider before a `tune`
  button that sits on a primaryContainer square (rounded-lg).
- Light shadow `0 1px 2px rgba(0,0,0,0.03)`; focus border turns primary.
- On S01/S02 the field is a decorative entry point (readonly in mockup) that opens S07.

### 4.5 Filter chip bar - `FilterChipBar` (S01, S02, S04, S07)
- Horizontally scrolling, no scrollbar, 20px side bleed (`-mx-5 px-5`).
- Two chip shapes: **S01/S02/S04** use 32px high rounded-lg (8px) chips with an icon and a
  label (All/grid_view, Links/link, Social/chat_bubble_outline, Videos/play_circle,
  Images/image, Articles/article, Notes/description, Other/more_horiz).
- **S07** uses pill chips (`rounded-full`), 12px labels, height ~30px, with a `check` icon
  on the selected "All" chip only.
- Selected = primary fill; unselected = surface + border. Dark inverts the fill.

### 4.6 Saved content row - `SavedContentTile` (S01, S02, S04, S05 list entrances, S07)
- Surface card, 1px border, radius 12px, padding 12px (S01/S02/S07) / 14px (S04),
  leading **56x56** thumbnail (S01/S02) or **48x48** icon tile (S04/S07); a
  14px round type badge sits bottom-right of the thumbnail with an 11px icon.
- Content: title 14px medium, truncate; type chip 11px + relative saved time 11px.
  S04 adds a subtitle line "Source • Yesterday".
- Trailing `more_vert` 18-20px button with a 6px padded 8px-radius hit area.
- Press/hover border becomes primary/60.

### 4.7 Collection card - `CollectionCard` (S01 compact, S03 grid)
- **S01 compact**: 40px icon tile + name 12px semibold + "12 items" 11px; 2-column grid,
  radius 12px, padding 12px.
- **S03 grid**: 2 columns, radius 16px, padding 14px, cover area 88-96px tall containing
  one or two mini preview tiles inside a `surfaceAlt` rounded box, an "N items" pill
  (dark) or no pill (light), title 14px semibold, description 12px `textSecondary`,
  footer `schedule` icon + "2 hours ago" 11px, trailing `more_vert`.
- Light card height ~192px; dark card 178-190px [ESTIMATED].
- Selected/hover lifts border to primary/60.

### 4.8 Content type badge - `TypeBadge`
- 11px medium label, 6px horizontal padding, 4-6px radius, either
  `surfaceAlt`+`textSecondary` (neutral) or a tinted pair (olive or sand, see 3.1).
- Used inside rows, on thumbnails (11px), and in S07 results (10px uppercase semibold).

### 4.9 Tag chip - `TagChip` (S05, S06)
- Rounded-full or 8px, background `surfaceAlt`, 12px label with "#", 6-8px padding,
  optional `close` 12-14px icon (S06) or read-only (S05).
- Includes an "+ Edit" text action (S05) or "+ Add Tag" outlined dashed-ish button (S06).

### 4.10 Primary button - `PrimaryButton`
- Full-width 48px, radius 12px, primary fill, white label 14px medium, optional 20px
  leading icon ("Save New Content", "Save to Library", "Create Collection",
  "Add Content", "Open Original").
- Variants: 44px compact (S04/S05), pill (S03 "+ New" 32px), dark text on sage (dark theme),
  16px radius (S10 Continue 48px with trailing `arrow_forward`).

### 4.11 Secondary / icon buttons - `SecondaryButton`, `IconActionButton`
- 44px outline buttons ("Share" with `share`, "Open Original" is primary), 44px icon-only
  square (favourite `star`, overflow `more_vert`), 40px round icon (back, leading back
  button on S04/S05/S08/S10).
- Text buttons: "See All" 12px primary, "Restore Purchases" 14px primary, "Cancel" in a
  dialog, "Clear"/"Apply" in S07 filter sheet.

### 4.12 Segmented control - `SegmentedControl` (S06, S08 icon picker)
- S06 content-type selector: 3 options in a 1-3 grid, height 40px, container `surfaceAlt`
  radius 12px padding 4px, selected = primary fill with white 13px semibold, unselected =
  transparent with `textSecondary`.
- S08 icon picker: 6 square icon buttons in a row (40px), selected = primary ring +
  primaryContainer fill; icons folder, auto_stories, star, image, smart_display, work.

### 4.13 Settings row - `SettingsTile` (S09)
- 48-56px row, 36px `surfaceAlt` icon tile (radius 12px), title 14px semibold,
  subtitle 12px truncated, trailing value text 13px + `chevron_right` 19px, or a Material
  switch, or a trailing amount ("38.4 MB", "14.2 MB", "Version 1.0.0").
- Grouped in a surface card with 1px border and `divide-y` hairline dividers; 16px radius.

### 4.14 Toggle switch - `AppSwitch` (S06, S09)
- Material 3 switch, 52x32px thumb-track, off = border color, on = primary track with a
  20px thumb; used for "Add to Favorites" and "Notifications".

### 4.15 Bottom sheet - `AppBottomSheet` (S08, S07 filter, S04 item menu context)
- Scrim `black/50` (light HTML uses `bg-black/50`), sheet surface elevated, radius 28px
  top corners, drag handle 40x4px, padding 20px, header title 20px bold + close circle.
- Variants: Create Collection form sheet (S08), compact filter sheet (referenced in S07 as
  an inline accordion, not a real sheet), contextual item action popover (S04).

### 4.16 Contextual menu / popover - `ItemActionMenu` (S04, S01/S02 overflow)
- Surface card, radius 12px, 1px border, width 224px (`w-56`), `shadow-xl`, 6px vertical
  padding, a 10px uppercase "ITEM OPTIONS" caption over a hairline.
- Items 28-32px rows, 18px leading icon, 12px medium label: Open Content, Edit Details,
  Remove from Collection, Add to Favorites, Share, Delete Content (error color, separated
  by a hairline).
- Anchored to the tapped `more_vert`, opens with a fade/scale, dismisses on scrim tap.

### 4.17 Empty state - `EmptyState` (S04, referenced for others)
- 56px circle `surfaceAlt` with 30px `folder_off` icon, title 16px semibold
  "Your collection is empty", explanatory line 12px `textSecondary`, primary "Add Content"
  button. In S04 it is an expandable reference block, not the primary screen state.
### 4.18 Collection picker row - `CollectionPickerRow` (S06, S05)
- 52px row, 32px icon tile, collection name 13px medium, "14 items saved" 11px
  `textTertiary`, trailing `unfold_more`/`expand_more` 20px.

### 4.19 Dialog - `AppDialog`
- Not designed as a separate mockup. `delete` and "Clear Cache" appear as rows; no
  confirmation dialog exists anywhere in the 20 files. Treat confirmation dialogs as
  not designed.

# 5. Navigation Map

**Entry screen: S01 Home.** The app opens on Home with the Home tab selected.

Bottom navigation (4 tabs, identical everywhere):
**Home -> S01**, **Saved -> S02**, **Collections -> S03**, **Settings -> S09**.
No tab exists for Search, Save New Content, Collection Details, Content Details,
Create Collection or Subscription.

Transitions visible in the mockups:

- S01 -> "Save New Content" -> **S06** Save Content (push, back arrow).
- S01 -> search field -> **S07** Search (S07 has no status bar and no bottom nav, so it
  behaves as a pushed page).
- S01 -> "Recently Saved" row -> **S05** Content Details.
- S01 -> "See All" (Recently Saved) -> **S02** Saved.
- S01 -> "See All" / collection card -> **S03** Collections / **S04** Collection Details.
- S01 -> "Go Pro" -> **S10** Subscription.
- S02 -> search field -> **S07** Search.
- S02 -> saved row -> **S05** Content Details.
- S02 -> `more_vert` on a row -> item action menu (pattern shown in S04).
- S03 -> "Create Collection" / "+ New" -> **S08** Create Collection sheet (modal over S03).
- S03 -> collection card -> **S04** Collection Details (Collections tab stays active).
- S03 -> "Go Pro" -> S10.
- S04 -> back arrow -> S03 (Collections tab).
- S04 -> "Add Content" -> **S06** Save Content (collection pre-filled).
- S04 -> search within collection: inline field, stays on screen.
- S04 -> `more_vert` on an item -> item action popover (in-screen modal).
- S04 -> empty-state "Add Content" -> S06.
- S05 -> back arrow -> previous list (S01 or S02; active tab is Saved in the mockup).
- S05 -> "Open Original" -> external browser (out of app).
- S05 -> "Share" -> system share sheet (not designed).
- S05 -> favourite `star` -> in-place toggle (selected state shown).
- S05 -> `more_vert` -> item action menu (not drawn as an overlay in S05).
- S05 -> collection picker row -> collection selection (not designed).
- S05 -> "+ Edit" on tags -> tag editing (not designed).
- S05 -> "Delete" -> delete confirmation (not designed).
- S06 -> back arrow -> S01.
- S06 -> segmented Link/Note/Custom -> in-place form switch (only Link is designed).
- S06 -> "Save to Library" -> previous screen (S01 assumed, not shown).
- S06 -> "Create Collection" -> **S08** sheet.
- S07 -> no back affordance is drawn; reached from S01/S02 search fields.
- S07 -> result row -> **S05** Content Details.
- S07 -> filter accordion expands in place (Clear / Apply inside).
- S08 -> close X / Cancel / scrim tap -> S03.
- S08 -> "Create Collection" -> closes sheet, returns to S03 (post-create list not shown).
- S09 -> any row -> not designed (rows are visual only).
- S09 -> "Go Pro" -> **S10**.
- S10 -> back arrow -> previous screen.
- S10 -> "Restore Purchases" -> store flow (not designed).
- S10 -> plan cards -> in-place radio selection.
- S10 -> "Continue" -> Google Play billing (not designed; no success/failure state).

Modal inventory: S08 bottom sheet (over S03), S04 item action popover, S07 filter accordion
(in-page, not a sheet), S10 paywall page (not a modal).
# 6. Per-Screen Specification

## S01 - Home ("Your Library")
- **Files**: `home_screen/light_theme/{code.html,screen.png}`, `home_screen/dark_theme/...`
- **Purpose**: dashboard and entry point for every flow.
- **Layout hierarchy**:
  Scaffold > Column > status bar (44px) > SingleChildScrollView (20px side padding,
  bottom padding 80px) > [Title header, Search field, Save Content card, Filter chips,
  "Recently Saved" header + 3 rows, "My Collections" header + 2 cards] > bottom nav
  (68px, overlay) > Android gesture bar.
- **Visible elements (exact copy)**:
  - Title "Your Library" (26px, 600), subtitle "Everything you save, in one place."
  - Go Pro chip: `workspace_premium` + "Go Pro".
  - Search field: placeholder "Search saved content...", trailing `tune`.
  - Save card: primary button `add_circle` + "Save New Content"; helper
    "Save links, posts, videos, notes and more."
  - Chips (selected first): `grid_view` "All" (selected), `link` "Links",
    `chat_bubble_outline` "Social", `play_circle` "Videos", `image` "Images",
    `description` "Notes", `more_horiz` "Other".
  - "Recently Saved" + "See All":
    1. "Minimal Workspace Inspiration" - "Social Post" / "Saved 2 hours ago"
       (person-glyph thumbnail, `chat_bubble` corner badge)
    2. "Complete Guide to Personal Finance" - "Article" / "Saved Yesterday"
       (document-glyph thumbnail, `article` badge, sand tint)
    3. "Useful Design Resources" - "Website" / "Saved 2 days ago"
       (globe-glyph thumbnail, `public` badge)
  - "My Collections" + "See All": "Reading List / 12 items" (`folder` tile),
    "Inspiration / 8 items" (`collections_bookmark` tile).
  - Bottom nav: Home (selected, filled), Saved, Collections, Settings.
- **Components**: 4.1-4.8, 4.10, 4.3.
- **States**: populated only. No empty library, loading, error or search-active state is
  designed. No selected-row state.
- **Interactions**: vertical scroll; chip bar horizontal scroll; rows and collection cards
  are tappable; `more_vert` overflow on rows is drawn but no menu is shown on this screen;
  search field is a read-only entry point; status bar is static.
- **Data shown**: item title, type, thumbnail, relative saved time, collection name and
  item count.
- **Light/dark differences**: tokens only (selected chip inverts fill; text/border swap).
- **Flutter**: `lib/features/home/presentation/home_screen.dart`; complexity **High**
  (hosts search, chips, list, collections, save CTA). Depends on 4.1-4.8 and opens
  S02/S03/S04/S05/S06/S07/S10.

## S02 - Saved
- **Files**: `saved_screen/light_theme/...`, `saved_screen/dark_theme/...`
- **Purpose**: full list of everything saved, with type filtering and sorting.
- **Layout hierarchy**: Scaffold > Column > status bar > scroll > title header > search >
  chips > list toolbar > 6 rows > bottom nav (Saved selected).
- **Elements**:
  - "Saved" (26px 600) + "Everything you've collected." + Go Pro chip.
  - Search field "Search your saved content..." + `tune` (readonly in mockup).
  - Chips: "All" selected, "Links", "Social", "Videos", "Images", "Articles", "Notes",
    "Other" (note: **Articles chip exists here, not on S01**).
  - Toolbar: "All Saved" + "48 items" pill; "Recently Saved" + `expand_more`;
    view-mode `view_list` button.
  - 6 rows: the three from S01 plus "Beautiful Architecture Collection" (Images,
    "Saved 3 days ago"), "Flutter Development Tutorial" (Video, "Saved 4 days ago"),
    "Ideas for My Next Project" (Note, "Saved 5 days ago").
  - Bottom nav with Saved selected.
- **Components**: 4.1-4.6, 4.8.
- **States**: populated only; no empty/all-filtered state, no loading, no multi-select.
- **Interactions**: rows tappable; `more_vert` per row (menu not drawn); sort dropdown and
  view toggle drawn but their alternatives are not.
- **Data**: title, type, relative saved time, total count (48), thumbnail.
- **Light/dark differences**: dark adds a secondary source line under each title
  ("Social Content", "Online Article", "Video Content", "Personal Note",
  "Image Collection") and swaps several type icons (`play_arrow`, `videocam`,
  `sticky_note_2`, `photo_library`) plus badge tints. The dark HTML page title is
  "Home Screen - Dark Theme" (metadata bug).
- **Flutter**: `lib/features/library/presentation/saved_screen.dart`; **High**.
  Depends on 4.1-4.6 and opens S05/S07.

## S03 - Collections
- **Files**: `collection_screen/light_theme/...`, `collection_screen/dark_theme/...`
- **Purpose**: browse and manage collections; host for Create Collection sheet.
- **Layout hierarchy**: Scaffold > Column > iOS status bar > scroll > header > search >
  stats strip > "My Collections" controls > 2-column grid > bottom nav (Collections
  selected).
- **Elements**:
  - "Collections" (26px 600) + "Organize everything your way." + Go Pro chip.
  - Search "Search collections..." + `tune`.
  - Stats: "COLLECTIONS / 8 Folders" (`folder`) and "SAVED ITEMS / 48 Items"
    (`bookmark`) in two half-width cards.
  - "My Collections" (17px 600) + "Recently Updated" `keyboard_arrow_down` + grid/list
    toggle (`grid_view` active, `view_list`) + "Create Collection" pill with `add`.
  - Cards: "Reading List / Articles and useful reads. / 2 hours ago / 12 items";
    "Inspiration / Ideas and creative references. / Yesterday / 8 items";
    "Work Resources / Useful tools and materials. / 2 days ago / 10 items";
    "Watch Later / Videos worth watching. / 2 days ago / 7 items". Each card has a cover
    area with one or two mini tiles, a `more_vert`, and a `schedule` icon in the footer.
  - Bottom nav Collections selected.
- **Components**: 4.1-4.4, 4.7, 4.8.
- **States**: populated; no empty collections state, no sort menu open, no list-mode render.
- **Interactions**: cards open S04; "Create Collection"/"+ New" opens S08; `more_vert` per
  card (menu not drawn); search field; toggle only shows grid selected.
- **Data**: collection name, description, icon set, item count, last updated.
- **Light/dark differences**: **structural**, not only color. Dark removes the sort dropdown
  and grid/list toggle, adds a count badge "8" next to "My Collections" and a "+ New"
  pill instead of "Create Collection", moves item counts into a pill inside each cover,
  and changes copy ("48 Saved" vs "48 Items", "Useful tools & materials.").
  Dark card descriptions also differ ("Thoughts & saved info.", "Useful tools & materials.").
- **Flutter**: `lib/features/collections/presentation/collections_screen.dart`; **High**.
  Depends on 4.1-4.4/4.7 and opens S04/S08/S10.

## S04 - Collection Details ("Reading List")
- **Files**: `collection_details/light_theme/...`, `collection_details/dark_theme/...`
- **Purpose**: one collection's header, search, filters and items.
- **Layout hierarchy**: Scaffold > Column > sticky app bar (back, title + "12 saved items",
  Go Pro) > scroll content > sticky bottom nav (Collections selected).
- **Elements**:
  - Header: back arrow, "Reading List" (20px bold), subtitle "12 saved items",
    single-line Go Pro chip, `more_vert` inside the cover card.
  - Cover card: 44px `auto_stories` tile, "Reading List", "12 items • Updated recently",
    description "Articles, useful resources and things worth reading later.",
    primary "Add Content" button (`add`) and outlined "Share" (`share`).
  - In-collection search: "Search in this collection..." + `tune`.
  - Chips: "All" with `done` (selected), Links, Social, Videos, Images, Articles, Notes,
    Other.
  - Items toolbar: "Collection Items" + "12 items" pill; "Recently Saved" `expand_more`;
    list/grid toggle (list active `format_list_bulleted`).
  - 6 items: "Complete Guide to Personal Finance" (Article, "Example Finance Website •
    Yesterday"), "How to Build Better Reading Habits" (Website, "Learning Resources •
    2 days ago"), "Useful Productivity Techniques" (Article, "Online Article • 3 days
    ago" - selected/highlighted), "Interesting Books for Personal Growth" (Social Post,
    "Social Content • 4 days ago"), "Learning New Skills Effectively" (Video,
    "Video Content • 5 days ago"), "My Reading Notes" (Note, "Personal Note • 6 days
    ago").
  - Contextual popover on item 3: "ITEM OPTIONS" caption, rows "Open Content",
    "Edit Details", "Remove from Collection", "Add to Favorites", "Share",
    "Delete Content" (error color).
  - Empty-state accordion "Empty State Reference Preview" (`preview`, `expand_more`) with
    `folder_off` circle, "Your collection is empty", "Add saved content to keep
    everything organized in one place.", "Add Content" button.
- **Components**: 4.1-4.6, 4.8, 4.10-4.11, 4.13 (toolbar), 4.16, 4.17.
- **States visible**: populated + item-selected with open menu + expanded empty-state
  reference. Not designed: loading, error, actual empty collection (only the reference
  block), search-active, grid mode.
- **Interactions**: back; search (inline); filter chips; sort; view toggle; row tap opens
  S05; `more_vert` opens the contextual menu; menu items are drawn but their outcomes are
  not (remove/delete flows undesigned).
- **Data**: collection name, description, item count, updated time; item title, type,
  source, saved time.
- **Light/dark differences**: dark menu is rendered open over the list; the empty-state
  label differs ("Empty State Blueprint Reference" with `check` vs "Empty State Reference
  Preview" with `done`); the ITEM OPTIONS caption is present only in light. Header copy
  is identical.
- **Flutter**: `lib/features/collections/presentation/collection_details_screen.dart`;
  **High**. Depends on S03 model, 4.6/4.16/4.17, opens S05/S06/S08.

## S05 - Content Details
- **Files**: `content_details/light_theme/...`, `content_details/dark_theme/...`
- **Purpose**: view one saved item, open the source, and organize it.
- **Layout hierarchy**: Scaffold > Column > sticky header (back, "Content Details" /
  "Your saved content.", Go Pro) > scroll > preview card > action row > organization card >
  More Information accordion > quick actions row > bottom nav (Saved selected).
- **Elements**:
  - Preview card: 16:9 photo thumbnail (wooden desk with notebook, calculator, plant);
    floating "ARTICLE" badge top-left (10px uppercase); source "Example Finance Website";
    right "Saved Yesterday" with a 6px primary dot; title "Complete Guide to Personal
    Finance" (18px bold, 2 lines); URL chip "example.com/personal-finance" with `link`
    and `open_in_new`; description "Explore practical financial planning, budgeting and
    money management strategies in one comprehensive guide."
  - Action row: "Open Original" (`open_in_new`, primary, 44px), "Share" (`share`,
    outlined), favourite icon button (`star`, selected = primary), `more_vert` icon button.
  - Organization card ("ORGANIZATION" 13px uppercase + "Organized in Library" 11px):
    Collection row "Reading List" + `unfold_more`; Tags row with "+ Edit" and chips
    "#Finance", "#Learning", "#Reading"; Saved Date row "November 28, 2026"
    (`calendar_today`).
  - "More Information" accordion (`info`, `expand_more`): Original URL
    "https://example.com/personal-finance", Content Type "Article (Auto-detected)",
    Date Added "Nov 28, 2026 · 14:22", Last Updated "Yesterday", Source
    "Example Finance Website".
  - Quick actions row: `tune` + "Quick actions available under More menu" +
    "Delete" in error color with `delete`.
  - Bottom nav, Saved selected.
- **Components**: 4.1-4.3, 4.8-4.11, 4.18.
- **States**: populated, favourite ON. Not designed: loading, error, missing thumbnail,
  long-title overflow states (title truncates to 2 lines by layout).
- **Interactions**: back; Open Original (external); Share (system); star toggles; overflow
  menu (not drawn); collection picker (not drawn); tag editing (not drawn); delete (no
  confirmation drawn).
- **Data**: title, source name, relative + absolute dates, URL, description, type,
  collection, tags, favourite flag.
- **Light/dark differences**: tokens only (photo unchanged; direct hex `#a6b27d` accent on
  the star in dark HTML, `#a6b478` on dark home).
- **Flutter**: `lib/features/content/presentation/content_details_screen.dart`; **High**.
  Depends on S01/S02 data and 4.8/4.11; opens system intents, S06 not directly.
## S06 - Save New Content
- **Files**: `save_new_content/light_theme/...`, `save_new_content/dark_theme/...`
- **Purpose**: add a link (or note/custom item) to the library, classify it, tag it and pick
  a collection.
- **Layout hierarchy**: Scaffold > Column > sticky header (title "Save Content" /
  "Keep anything worth saving." + Go Pro) > scroll (24px top offset for the fixed header,
  28px bottom padding) > type segmented control > Add a Link card > Content Type >
  Additional Details > Save To Collection > Additional Options > primary action >
  bottom nav (Home selected).
- **Elements**:
  - "WHAT WOULD YOU LIKE TO SAVE?" (11px uppercase `textTertiary`).
  - Segmented: `link` "Link" (selected, primary fill), `edit_note` "Note",
    `add_circle` "Custom".
  - "Add a Link" card: heading 17px bold, helper "Paste a link from any website or social
    platform."; URL field (`link`, value "https://designsystems.io/foundations",
    "Paste" button with `content_paste`); "Paste from Clipboard" (`content_paste_go`)
    plus "Websites, posts, articles & more" helper.
  - "Content Type": select row with `auto_awesome` "Automatic", chip "Article / Guide",
    `expand_more`; caption "Automatically classified into Website, Social, Video, Image,
    Article, or Other."
  - "ADDITIONAL DETAILS": "TITLE" field "Color Tokens & Semantic Palettes";
    "DESCRIPTION" textarea (2 rows) "Practical architecture for multi-theme digital
    utilities."
  - "SAVE TO COLLECTION": picker "Work Resources / 14 items saved" (`folder`,
    `unfold_more`); "+ Create Collection".
  - "ADDITIONAL OPTIONS": "Add to Favorites" with switch ON; "Tags" row with chips
    "#design", "#tokens" (each with `close`), and "+ Add Tag".
  - Primary "Save to Library" (`bookmark` filled).
  - Bottom nav Home selected.
- **Components**: 4.1-4.3, 4.9-4.10, 4.12, 4.14, 4.18.
- **States**: Link form populated; switch on. Not designed: Note form, Custom form,
  validation/error, loading, success, empty link field.
- **Interactions**: back; segmented switch; paste URL/from clipboard; content-type
  dropdown; typing title/description; collection picker; "Create Collection" opens S08;
  favourite toggle; add/remove tags; "Save to Library" submits.
- **Data**: url, title, description, detected type, collection, tags[], favourite.
- **Light/dark differences**: none in copy or structure (only tokens). Dark Cancel/.. no
  Cancel exists; dark field borders use `#414638`.
- **Flutter**: `lib/features/content/presentation/save_content_screen.dart`; **High**.
  Depends on collections/tags data and 4.9-4.14; opens S08.

## S07 - Search
- **Files**: `search_screen/light_theme/...`, `search_screen/dark_theme/...`
- **Purpose**: full-text search over saved content with filters.
- **Layout hierarchy**: No Scaffold chrome visible: body > search field row > chip row >
  results column > inline filter accordion. **No status bar, no header, no bottom nav**
  in either theme.
- **Elements**:
  - Search field: value "design", leading `search`, trailing `cancel` (clear), 1px
    vertical divider, `tune` button on a `primaryContainer` rounded-lg square.
  - Chips (pill): `check` "All" (selected), "Links", "Social", "Videos", "Images",
    "Articles", "Notes", "Other".
  - 6 result rows (40px icon tile): "Minimal Workspace Design Inspiration"
    (SOCIAL POST / "Social Content", `forum`), "Best Websites for Creative Design
    Resources" (WEBSITE / "designresources.example.com", `language`), "Modern Interior
    Design Ideas" (ARTICLE / "Design Magazine", `article`), "Creative UI Design
    Inspiration" (VIDEO / "Video Content", `play_circle`), "Beautiful Minimalist
    Photography" (IMAGE / "Image Collection", `photo_library`), "Ideas for My Next
    Design Project" (NOTE / "Personal Note", `edit_note`).
  - Filter accordion "Filter Interaction Reference" (`tune`): "CONTENT TYPE" chips
    (All selected, Links, Social, Videos, Images, Articles, Notes, Other), "DATE SAVED"
    (Any Time selected, Today, Last 7 Days, Last 30 Days), "COLLECTION" (All Collections
    selected, Reading List, Inspiration, Work Resources), footer "Clear" / "Apply".
- **Components**: 4.4-4.6, 4.8, 4.10-4.11.
- **States**: active query with 6 results + expanded filter reference. Not designed: empty
  query, no results, loading, error, search history/suggestions, applied-filter state.
- **Interactions**: type to query; clear; toggle filter accordion; select chips; apply/
  clear; tap result.
- **Data**: query text, filters (type, date range, collection), result title/type/source.
- **Light/dark differences**: tokens only; the selected "All" chip is filled olive with
  white text in light and sage with dark text in dark.
- **Flutter**: `lib/features/search/presentation/search_screen.dart`; **Med** (no nav/header).
  **Route into it is undesigned** (see section 9).

## S08 - Create Collection (modal)
- **Files**: `create_collection/light_theme/...`, `create_collection/dark_theme/...`
- **Purpose**: create a collection from a bottom sheet over the Collections screen.
- **Layout hierarchy**: Scaffold body = dimmed S03 (status bar, title, search, stats, 2x2
  grid cropped, bottom nav) > scrim > bottom sheet (drag handle, header, name field,
  description, icon picker, actions, home indicator).
- **Elements**:
  - Drag handle 40x4px; "Create Collection" (20px bold);
    "Organize your saved content in one place."; close circle (`close`).
  - "Collection Name *" label; field with `folder` icon and value "Design Systems".
  - "Description (optional)" label (right aligned "(optional)"); textarea value
    "Tokens, component specs, and pattern explorations."
  - "Choose Collection Icon": 6 buttons - `folder` (selected: primary ring, container
    fill), `auto_stories`, `star`, `image`, `smart_display`, `work`.
  - Actions: "Cancel" and "Create Collection" (primary, `add`).
  - iOS home indicator bar.
- **Components**: 4.10-4.12, 4.15.
- **States**: valid/empty name filled; selected icon. Not designed: name validation
  error, duplicate name, saving/loading, success.
- **Interactions**: type name/description; pick icon; cancel/close/scrim dismiss;
  create (returns to S03).
- **Data**: name (required), description (optional), icon key, item count 0.
- **Light/dark differences**: backdrop item counts differ (light "18 articles / 12 visual
  notes / 9 links / 9 videos"; dark "14 items / 22 items / 7 items / 5 items"), the
  description placeholder differs ("Tokens, component specs, and pattern explorations."
  vs "Foundations, atomic styles, and interaction states"), and dark Cancel is an
  outlined button.
- **Flutter**: `lib/features/collections/presentation/create_collection_sheet.dart`
  (showModalBottomSheet, isScrollControlled); **Med**. Depends on S03 refresh.

## S09 - Settings
- **Files**: `settings_screen/light_theme/...`, `settings_screen/dark_theme/...`
- **Purpose**: app preferences, data management, privacy, notifications, support.
- **Layout hierarchy**: Scaffold > Column > status bar > header (title + "Customize your
  experience." + Go Pro) > scroll (5 sections) > version footer > bottom nav (Settings
  selected).
- **Elements**:
  - "APPEARANCE": "Theme" / "Choose how the application looks." with value
    "System Default" + `chevron_right`; "App Appearance" / "Customize your visual
    experience."
  - "DATA & STORAGE": "Backup & Restore" / "Back up and restore your saved content.";
    "Import Content" / "Import previously saved content."; "Export Content" / "Export
    your saved content."; "Storage Management" / "View and manage application storage."
    + "38.4 MB"; "Clear Cache" / "Remove temporary cached files." + "14.2 MB".
  - "PRIVACY & SECURITY": "Privacy" / "Manage privacy preferences.";
    "Permissions" / "Manage application permissions."; "Data Management" / "Manage your
    locally stored content."
  - "NOTIFICATIONS": single row "Notifications" / "Manage application notifications."
    with a switch ON.
  - "SUPPORT & INFORMATION": "Help & Support" / "Get help with using the application.";
    "Send Feedback" / "Share suggestions or report a problem."; "Rate This App" / "Share
    your experience."; "About" / "Application information and version details." +
    "Version 1.0.0".
  - Footer note "Digital Content Vault • Build 142".
  - Bottom nav Settings selected.
- **Components**: 4.1-4.3, 4.13, 4.14.
- **States**: all switches on; no sub-screens designed; no search inside settings.
- **Interactions**: rows look tappable but destinations are undesigned; notification
  switch is interactive; Go Pro opens S10.
- **Data**: theme mode, notification flag, storage numbers (38.4 MB used, 14.2 MB cache),
  app version 1.0.0 / build 142.
- **Light/dark differences**: dark Go Pro label wraps to two lines (overflow bug); dark
  subtitles are ellipsized ("Choose how the applic...", "View and manage application s...");
  dark bottom nav overlaps the lower sections because the content lacks enough bottom
  padding.
- **Flutter**: `lib/features/settings/presentation/settings_screen.dart`; **Med**
  (mostly static rows). Depends on theme controller.

## S10 - Subscription ("Go Pro")
- **Files**: `subscription_screen/light_theme/...`, `subscription_screen/dark_theme/...`
- **Purpose**: selling the Pro upgrade and starting Google Play billing.
- **Layout hierarchy**: rounded device shell > Column > header (back, "Restore Purchases")
  > scroll (hero emblem, hero copy, benefits card, plan cards, Continue, billing note,
  legal footer). **No status bar, no bottom nav, no app bar title.**
- **Elements**:
  - Back arrow (40px round), "Restore Purchases" text button (primary, 14px semibold).
  - Emblem: 64px `rounded-2xl` `primaryContainer` tile, `workspace_premium` 30px,
    small primary dot at top-right, 2px background ring.
  - Hero: "Get More From Your Library" (24px bold, centered); "Enjoy more flexibility
    and better ways to save and organize your favorite content." (14px, max width 300px).
  - "YOUR PRO BENEFITS" + card with 3 rows: `folder_managed` "More Room for Your Library"
    / "More flexibility for keeping saved content organized."; `auto_stories` "Better
    Content Organization" / "More ways to manage your saved information."; `handyman`
    "Additional Library Tools" / "More control over managing your personal collection."
  - "CHOOSE YOUR PLAN" + "Cancel anytime"; Yearly card selected (2px primary border, radio
    filled, "POPULAR" pill top-right): "Yearly • Every year", "Billed annually",
    "[Yearly Price]", "Google Play"; Monthly card: "Monthly • Every month",
    "Billed monthly", "[Monthly Price]", "Google Play".
  - "Continue" primary 48px + `arrow_forward`; note `verified_user` "Subscription billing
    is handled through Google Play."
  - Footer: "Subscription renews automatically unless cancelled according to the applicable
    subscription terms." + "Terms of Service • Privacy Policy".
- **Components**: 4.3 (variant), 4.10, 4.15 (emblem/shell).
- **States**: yearly selected; price placeholders. Not designed: loading prices, purchase
  in progress, success, error/restore result, free-tier comparison.
- **Interactions**: back; restore purchases; select plan; continue (Play billing).
- **Data**: plan ids, billing period, localized price string, purchase state.
- **Light/dark differences**: light sits inside a rounded 32px shell with `#ECEAE2`
  backdrop; dark is nearly full-bleed. Otherwise tokens only.
- **Flutter**: `lib/features/subscription/presentation/subscription_screen.dart`;
  **Med**. Depends on a billing decision (see section 9).
# 7. Recommended Build Order

Order is driven by dependency: tokens first, then components those tokens style, then the
shell, then screens that consume the components and data.

**Step 1 - Design tokens and theme**
- `lib/core/theme/app_colors.dart` (light + dark token pairs from 3.1)
- `lib/core/theme/app_typography.dart` (3.2), `app_spacing.dart` (3.3),
  `app_radii.dart` / shadows (3.4-3.5)
- `lib/core/theme/app_theme.dart` with `ThemeData` light/dark and
  `ThemeMode.system` (settings exposes "System Default")
Reason: every screen references these tokens; nothing else can be styled first.

**Step 2 - Shared primitives**
- `lib/core/widgets/app_bottom_nav.dart` (4.1, two variants: plain and pill-selected)
- `lib/core/widgets/app_screen_header.dart` (4.2), `pro_chip.dart` (4.3),
  `app_search_field.dart` (4.4), `filter_chip_bar.dart` (4.5, rounded-lg and pill modes),
  `type_badge.dart` (4.8), `primary_button.dart` / `secondary_button.dart` /
  `icon_action_button.dart` (4.10-4.11), `app_switch.dart` (4.14), `tag_chip.dart` (4.9),
  `settings_tile.dart` (4.13), `app_bottom_sheet.dart` (4.15),
  `item_action_menu.dart` (4.16), `empty_state.dart` (4.17)
Reason: these appear on 3+ screens each; building them once avoids divergent copies.

**Step 3 - Data layer skeleton (hints only, no DB chosen)**
- Domain models from section 8 and a repository interface, plus an in-memory
  implementation for UI work.
Reason: list/card widgets need item and collection shapes.

**Step 4 - Composite content widgets**
- `saved_content_tile.dart` (4.6) and `collection_card.dart` (4.7, compact + grid)
Reason: reused by S01, S02, S03, S04, S07.

**Step 5 - App shell and routing**
- `lib/app.dart`, `lib/core/navigation/app_router.dart`, a nav shell with the four tabs.
Reason: screens can then be built individually against real navigation.

**Step 6 - S01 Home**
Reason: entry screen and hub for all other flows; exercises every primitive.

**Step 7 - S02 Saved**
Reason: reuses the tile, toolbar and chips; smallest new surface (sort/view toolbar).

**Step 8 - S03 Collections + S08 Create Collection sheet**
Reason: S08 is a modal over S03 and needs the collection model; build them together.

**Step 9 - S04 Collection Details**
Reason: depends on S03 and the tile/menu/empty state; adds the in-collection search and
contextual menu.

**Step 10 - S05 Content Details**
Reason: depends on the tile/tag/collection picker and the saved item model; mostly
composition plus the Organization card.

**Step 11 - S06 Save Content**
Reason: writes to the collection and tag models and needs the collection picker; the most
form-heavy screen, easier once collections exist.

**Step 12 - S07 Search**
Reason: needs the tile, filters and a queryable repository; navigation entry must be
decided first (section 9).

**Step 13 - S09 Settings**
Reason: depends on the theme controller and storage stats; the rest is static rows.

**Step 14 - S10 Subscription**
Reason: independent and lowest dependency; also blocked on the billing decision
(real Google Play billing vs a static Pro screen).

# 8. Data Model Hints

The UI implies these entities. Field names are suggestions; no database is chosen here.

**SavedItem**
- id
- title (e.g. "Complete Guide to Personal Finance")
- url (nullable for notes/custom)
- description (optional)
- type: one of Website, Social, Video, Image, Article, Note, Custom
  (chips say "Links" but the item type badge says "Website"; "Social Post" chip vs
  "Social" type)
- sourceName ("Example Finance Website", "Learning Resources", "Design Magazine")
- thumbnail ref (mockups draw placeholder glyphs and one real photo)
- collectionId (single collection per item; no multi-collection UI is designed)
- tags: list of tag ids
- savedAt / updatedAt (UI shows "Saved 2 hours ago", "November 28, 2026",
  "Nov 28, 2026 · 14:22")
- isFavorite (bool; S05 shows a selected star)
- derived: relative saved time, type label, icon, tint

**Collection**
- id, name, description, iconKey (folder / auto_stories / star / image / smart_display /
  work / palette / lightbulb / collections_bookmark), createdAt, updatedAt
- derived: itemCount, lastUpdatedLabel, cover preview (up to 2 item thumbnails)

**Tag**
- id, name ("design", "tokens", "Finance", "Learning", "Reading")
- No color is defined in the mockups; chips are neutral.

**Preferences / settings**
- themeMode (System Default shown), notificationsEnabled (on), storage usage values
  (38.4 MB used, 14.2 MB cache), app version ("1.0.0", build "142")

**SubscriptionState**
- plan (yearly/monthly), localized price string, purchase/renewal state
- Paywall copy references a higher library capacity ("More Room for Your Library") but no
  numeric free/pro limits are given anywhere.

Relationships:
- Collection 1 - many SavedItem (each item belongs to at most one collection).
- Tag many - many SavedItem.
- No user, account or sync entity (app is local-only, no login).

# 9. Gaps, Conflicts & Open Questions

1. **Search has no route in or out.** S07 has no status bar, no back arrow and no bottom
   nav; the only entries are the read-only search fields on S01/S02. There is no Search tab
   in the 4-tab nav, so it is unknown how S07 is pushed or dismissed.
2. **Light and dark are not the same screens.** S03 swaps a sort dropdown + grid/list
   toggle + wide "Create Collection" button for a "+ New" pill and a count badge; S02 adds
   source subtitles and different icons; S04 changes empty-state copy and loses the
   "ITEM OPTIONS" caption; S08 changes backdrop counts and the description placeholder.
   Only colors should change between themes, so someone must pick the canonical structure.
3. **Counts contradict each other.** Reading List is "12 items" (S01/S03/S04) but
   "18 articles" in the S08 light backdrop and "14 items" in the S08 dark backdrop;
   Work Resources is "10 items" (S03) but "14 items saved" (S06); totals are "48 items"
   (S02/S03) and "48 Saved" (S03 dark). No single source of truth for counts.
4. **No empty, loading, error or first-run states.** A brand-new local library has no
   content, yet every screen is drawn populated. The only empty state is a reference block
   inside S04. No loading skeletons, no error/retry, no "0 items" collections.
5. **Paywall is unfinished and contradictory.** Prices are "[Yearly Price]" /
   "[Monthly Price]" placeholders; nothing says what free vs Pro actually limit
   ("More Room for Your Library" has no number); "Cancel anytime", restore and renew copy
   imply Google Play billing, which conflicts with "fully offline, no account" positioning
   (billing needs Play services and network).
6. **The "Go Pro" chip overflows in dark Settings.** It wraps to two lines in the dark
   render, so the chip must be single-line with a fixed height.
7. **Settings rows lead nowhere.** Theme, App Appearance, Backup & Restore, Import/Export,
   Storage Management, Clear Cache, Privacy, Permissions, Data Management, Help, Feedback,
   Rate, About are all drawn as chevron rows with no destination, no picker, and no
   confirmation dialogs. Theme selection in particular has no UI despite "System Default".
8. **No tag management.** Tags exist on items and in Save Content (add/remove), but there
   is no screen to rename, merge, or delete tags, and no tag list/filter screen.
9. **No collection management beyond creation.** There is no edit/delete collection flow
   (the S03 `more_vert` menu is never drawn), no reorder, and no "remove item from
   collection" confirmation.
10. **Dates are inconsistent.** S05 shows "Saved Yesterday", "November 28, 2026" and
    "Last Updated Yesterday" simultaneously; S04 uses relative strings ("2 days ago") and
    S05 uses absolute ("Nov 28, 2026 · 14:22"). Relative vs absolute formatting rules are
    undefined.
11. **Content types disagree.** Chips say "Links"/"Social", badges say "Website"/"Social
    Post"; S01 has no "Articles" chip while S02/S04/S07 do; the automatic classifier lists
    "Website, Social, Video, Image, Article, or Other" but the UI also has Note and
    Custom. The type enum must be fixed.
12. **Note and Custom save forms are undesigned.** The segmented control shows three
    modes, but only the Link form exists. Note fields (title/body), Custom fields, and
    their validation are missing.
13. **No search results/empty states, history or suggestions.** S07 always shows six
    results even before typing, and filters are an inline "reference" accordion rather
    than a real sheet.
14. **Dark-specific quality issues.** S09 dark nav overlaps content (insufficient bottom
    padding); S02 dark HTML page title says "Home Screen"; the dark S03 has no sort
    control, so collection sorting is undefined in dark.
15. **Share, browser, delete and backup behaviors are unspecified.** Share is assumed to be
    the system share sheet; "Open Original" opens an external browser; Delete has no
    confirmation; backup/import/export formats and file locations are not designed.
16. **Layout is phone-only.** All screens are fixed 393x852; there is no tablet, landscape
    or large-font layout, and status-bar presence is inconsistent (S01/S02/S03/S09 have it,
    S04/S05/S06/S07/S08(dark backdrop)/S10 do not).
17. **Thumbnails are placeholders.** The mockups use drawn glyphs except one real photo;
    thumbnail sourcing (favicon, Open Graph image, user image) and storage are undefined.
18. **No sort alternatives shown.** "Recently Saved"/"Recently Updated" dropdowns exist
    but no menu content (oldest, A-Z, type) is designed.
