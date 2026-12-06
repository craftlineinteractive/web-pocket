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

### 4.18 Collection picker row - `Collection
