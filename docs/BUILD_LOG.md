# Web Pocket - Build Log

UI-only phase. No business logic, no state management package, no database,
no routing package, no network calls.

## Batch 1 - Foundation, theme, dummy data, shell, S01, S02

### Pre-flight findings

- Repo existed on `main` with 4 commits (initial Flutter project + mockup
  documentation). Branch for this work: `ui/b1-foundation-home-s02`.
- `web pocket mockups/` is 4.3 MB, so it was already committed; no size problem.
- `material_ui` **is the official Flutter Material library**. Its pubspec declares
  `repository: https://github.com/flutter/packages/tree/main/packages/material_ui`
  and the README states it was decoupled from `package:flutter/material.dart`
  (which is now a re-export shell). It ships 274 source files including
  `ThemeData`, `ThemeExtension`, `Scaffold`, `NavigationBar`, `ListView`,
  `Card`, `Chip`, `FilledButton`, `FutureBuilder`, `IndexedStack`.
  **Decision: keep it** and import `package:material_ui/material_ui.dart`
  everywhere. `SystemUiOverlayStyle` still comes from
  `package:flutter/services.dart`, which `material_ui` does not export.
- The `flutter analyze` run needs `AppTypography` styles as instance getters, not
  statics, because `context.text` is an instance extension (see deviation D1).

### Font

The mockup uses Inter (Google Fonts). `google_fonts` is forbidden and the app is
offline-first, so Inter 4.1 (SIL Open Font License) is bundled from the official
release as `assets/fonts/Inter-{Regular,Medium,SemiBold,Bold}.ttf`, registered in
`pubspec.yaml` under family `Inter`. License copied to
`assets/fonts/Inter-LICENSE.txt`. No network access at runtime.

### Light/Dark conflicts

The prompt requires one structure per screen. Rule applied: use the more
complete variant as the single structure, add elements from the other only when
they do not conflict, and keep the **light copy** when only text differs.

| # | Screen | Light | Dark | Decision |
|---|--------|-------|------|----------|
| 1 | S02 saved rows | title + type chip + "Saved ..." | adds a source line ("Social Content", "Online Article", "Video Content", "Personal Note", "Image Collection") under the title | **Not adopted.** The light structure is the base; the extra line would need a second row and is not in the light pair. Reported as a deviation. |
| 2 | S02 row icons | `play_circle`, `image`, `article`, `description` | `play_arrow`, `photo_library`, `videocam`, `sticky_note_2` | **Light icons adopted** (`Icons.play_circle`, `Icons.image`, `Icons.description`, `Icons.edit_note`). Icon choice is not a layout difference and the light pair is the reference. |
| 3 | S02 page title metadata | "Saved Screen - Light Theme" | "Home Screen - Dark Theme" | Metadata bug in the export; treated as S02 in both themes. |
| 4 | S01 filter chips | no "Articles" chip (All, Links, Social, Videos, Images, Notes, Other) | same | S01 is **missing** the Articles chip that S02/S04/S07 have. Decision: use the complete 8-chip set on both screens (superset rule), so a user can filter articles from Home. |
| 5 | S01 icon tints | website = olive `#E8ECD9`/`#687747`; article = sand `#F0EFE7`/`#9A7659` | same roles | Adopted as-is; see deviation D2 (thumbnail tint mapping). |
| 6 | S01/S02 selected chip | olive fill + white label | sage fill + dark label | Theme token only, no structural change. |
| 7 | S01/S02 bottom nav | filled icon + colored label, no pill | same | Identical; only colors change. |
| 8 | S01/S02 Go Pro chip | 32px pill, 12px label | same | Identical; single-line label enforced (the dark S09 render wraps it). |

Screens S03, S04, S08 also have structural light/dark differences per MOCKUP.md
section 9, but they are out of scope for this batch and are not resolved here.

### Decisions and deviations

- **D1 - Typography access.** `AppTypography` exposes instance getters so
  widgets read `context.text.screenTitle`, and `AppTheme` builds its `TextTheme`
  from one `const AppTypography()`. No text style is declared in a screen widget.
- **D2 - Thumbnail tints.** MOCKUP.md records inconsistent tints for website and
  social between screens. For S01/S02 the HTML uses **sand for article and
  video**, **olive for website, social, image and note**. `TypeThumbnail`
  implements exactly that.
- **D3 - Thumbnails are drawn, never fetched.** Every thumbnail is a tinted block
  with the type icon plus a corner badge, matching the SVG glyphs in the mockup.
  No `Image.network` anywhere; the app runs in airplane mode.
- **D4 - Counts are derived.** `LibrarySnapshot.countInCollection` and
  `countOfType` compute counts from `items.json` at runtime. No count is stored
  in JSON, which is why Home shows "5 items" for Reading List while the mockup's
  SVG says 12 - the dummy data has 5 items in that collection.
- **D5 - Icon set.** The mockup uses Material Symbols Rounded. Bundling that font
  was not requested, so the nearest Material Icons are used (`Icons.public`,
  `Icons.chat_bubble`, `Icons.auto_stories`, ...). Sizes match the mockup.
- **D6 - Loading state.** `FutureBuilder` shows a centered
  `CircularProgressIndicator` while the JSON loads. The mockup designs no loading
  state for S01/S02, so this is an addition, marked as not designed.
- **D7 - Empty state.** S02 renders a minimal centered text block when the item
  list is empty. MOCKUP.md says no empty state is designed for S01/S02; this is a
  defensive branch, not a designed screen.
- **D8 - Font metrics.** The mockup's 393x852 design maps to roughly 412dp on a
  Pixel 6 Pro, so line lengths render slightly longer than the PNG. Sizes,
  weights and spacings are unchanged.
- **D9 - Test hook.** `LibraryLoader.prime` lets widget tests inject a parsed
  snapshot; asset platform-channel replies do not complete inside `pumpAndSettle`
  fake async. Production code never calls it.
- **D10 - View-mode toggle on S02** is drawn (list icon, primary color) but the
  grid layout is not designed, so the tap is a TODO(logic) no-op.

---

## Commit 1 - `chore: set up folder structure, assets and dependencies`

- **Files**: `pubspec.yaml` (assets + Inter font family), `assets/fonts/*`,
  `assets/dummy/*.json`, `lib/app/`, `lib/core/`, `lib/data/`, `lib/features/`,
  `docs/BUILD_LOG.md`.
- **Decisions**: keep `material_ui`; bundle Inter instead of `google_fonts`;
  register `assets/dummy/` and the four font weights.
- **Verified**: `flutter analyze` clean, `flutter test` 4/4, app installed and
  launched on the Pixel 6 Pro emulator in light and dark.

---

## Commit 2 - `feat(theme): add light and dark theme tokens`

- **Files**: `lib/core/theme/app_colors.dart`, `app_typography.dart`,
  `app_spacing.dart`, `app_theme.dart`.
- **Exact tokens** [FROM HTML]: every hex in MOCKUP.md 3.1 for both themes,
  the Inter type scale (32/26/22/18/16/14/12/10 px with the recorded line
  heights and letter spacings), spacing scale (4/8/12/16/24/32 + 20px screen
  padding), radii (8/12/16/999), shadows.
- **Mapped into**: `ColorScheme` (24 roles), `TextTheme`, `AppBarTheme`,
  `CardTheme`, `ChipTheme`, `InputDecorationTheme`, `FilledButtonTheme`,
  `TextButtonTheme`, `OutlinedButtonTheme`, `IconButtonTheme`,
  `NavigationBarTheme`, `TooltipTheme`, `BottomSheetTheme`,
  `ProgressIndicatorTheme`.
- **Status bar**: `SystemUiOverlayStyle.dark` in light, `.light` in dark, so the
  icons follow the theme.
- **Verified**: analyze clean, tests 4/4, dark theme confirmed on device.

---

## Commit 3 - `feat(data): add models and dummy JSON data source`

- **Files**: `lib/data/models/{item_type,saved_item,collection,tag}.dart`,
  `lib/data/dummy/{dummy_data_source,library_snapshot,library_loader}.dart`,
  `assets/dummy/{items,collections,tags}.json`.
- **Data**: 22 items covering all 7 types, 7 collections, 10 tags.
- **Derived counts**: `countInCollection`, `countOfType`, `unfiledCount`,
  `itemsOfType` - no count is ever read from JSON.
- **Verified**: analyze clean, tests 4/4 (the smoke test loads the real JSON).

---

## Commit 4 - `feat(ui): add shared widgets for home and saved`

- **Files**: `lib/core/widgets/` - `type_thumbnail`, `type_badge`, `pro_chip`,
  `app_search_field`, `filter_chip_bar`, `saved_content_tile`, `collection_card`,
  `section_header`, `primary_button`, `screen_header`, `app_bottom_nav`;
  `lib/core/constants/app_strings.dart`.
- **Sizes** [FROM HTML]: 56px thumbnail, 32px chips, 46px search field, 48px
  primary button, 40px collection tile, 68px bottom nav, 12px card radius.
- **Accessibility**: every icon-only button has a `tooltip` (which also supplies
  the semantics label), icon buttons use the 48x48 minimum target, rows and chips
  carry `Semantics(button: true, selected: ...)`.
- **Verified**: analyze clean, tests 4/4, all widgets rendered on device.

---

## Commit 5 - `feat(shell): add bottom navigation shell with placeholder tabs`

- **Files**: `lib/app/app.dart`, `lib/app/app_shell.dart`, `lib/main.dart`,
  `lib/features/placeholders/tab_placeholder_screen.dart`.
- **Behaviour**: `IndexedStack` keeps all four tab subtrees mounted, so the
  selected chip and scroll offset survive tab switches. Collections and Settings
  are `TabPlaceholderScreen`s showing only the tab name.
- **Deviations**: the mockups show no FAB or center action button, so none is
  added.
- **Verified**: analyze clean, tests 4/4 (including tab switching), device check
  in both themes.

---

## Commit 6 - `feat(home): build home screen UI (S01)`

- **Files**: `lib/features/home/presentation/home_screen.dart`,
  `widgets/home_save_card.dart`.
- **Exact copy** [FROM HTML]: "Your Library", "Everything you save, in one
  place.", "Search saved content...", "Save New Content", "Save links, posts,
  videos, notes and more.", "Recently Saved", "See All", "My Collections",
  "Go Pro".
- **Structure**: `CustomScrollView` with `SliverList` sections and a `SliverGrid`
  for collections (2 columns, 66px main-axis extent). Section gap 20px, list gap
  10px, screen padding 20px, 80px bottom clearance.
- **Visual-only state**: selected filter chip (StatefulWidget, `setState`).
- **Verified**: light + dark screenshots on the Pixel 6 Pro; 360x640 at text
  scale 1.3 with no overflow.

---

## Commit 7 - `feat(library): build saved screen UI (S02)`

- **Files**: `lib/features/library/presentation/saved_screen.dart`,
  `widgets/saved_list_toolbar.dart`.
- **Exact copy** [FROM HTML]: "Saved", "Everything you've collected.", "Search
  your saved content...", "All Saved", "Recently Saved".
- **Counts**: the "N items" pill is `data.items.length` (22), not the mockup's
  hardcoded 48.
- **Deviation fixed during review**: the toolbar's title was truncating to
  "All Sav..." on the first build because a `Spacer` competed with the flexible
  title; the left group is now `Expanded` and the title only ellipsizes at
  360dp with text scale 1.3.
- **Verified**: light + dark screenshots, 360x640 at 1.3 with no overflow.

---

## Commit 8 - `test: update smoke test and build log`

- **Files**: `test/widget_test.dart`, `docs/BUILD_LOG.md`.
- **Tests** (4): builds in light and shows the bottom nav; builds in dark theme
  and reports `Brightness.dark`; tab switching keeps Home mounted in the
  `IndexedStack`; no overflow at 360x640 with text scale 1.3.
- **Note**: asset loads do not complete inside `pumpAndSettle` fake async, so the
  test loads the real JSON through `tester.runAsync` and primes
  `LibraryLoader.prime`.
- **Final verification**: `flutter analyze` -> No issues found; `flutter test`
  -> 4/4 passed; release APK built (43.0 MB, 17.2 MB on first build) and
  installed on the Pixel 6 Pro emulator (1440x3120 @ 560dpi), checked in light
  and dark, plus a 720x1280 @ 320dpi / font_scale 1.3 pass.

---

## Batch 2 - Navigation plumbing, S03, S04, S08, S05

### Pre-flight findings

- Branch `ui/b1-foundation-home-s02` was clean and merged locally into `main`
  (`7e3906d`, `--no-ff`, message `"merge: B1 foundation, home and saved UI"`),
  and branch `ui/b2-collections-details` was created from `main`.
- `flutter analyze` (0 issues) and `flutter test` (4/4) passed before any edits.
- Screen IDs and names match `MOCKUP.md` section 2: S03 Collections, S04
  Collection Details, S08 Create Collection (bottom sheet), S05 Content Details.
- **Font-size investigation (Step 0.4):** Measured `"Your Library"` (`screenTitle`,
  `fontSize: 26`, `w600`, `letterSpacing: -0.3`) on the Pixel 6 Pro emulator
  (`1440x3120` @ `560 dpi` = `3.5x`, `411.4 dp` width, `font_scale = 1.0`): ink
  bounds are `520x77 px` = `148.6x22.0 dp`. In the `393px` mockup PNG (`688x1600`
  = `1.75x`), the title is `255x44 px` = `145.7x25.1 CSS px`. Text sized in dp
  does **not** scale with screen width (`+4.7%` is the viewport width difference
  between `393px` and `411.4dp`, giving rows slightly more horizontal space, plus
  ~2% glyph width variance from `-0.3` vs Tailwind `tracking-tight`). No theme
  bug exists.

### Light/Dark conflicts (B2)

Rule: use the more complete variant as the single structure for both themes,
take copy from Light when only text differs, and add non-conflicting elements
from Dark.

| # | Screen | Light | Dark | Decision |
|---|--------|-------|------|----------|
| 1 | S03 header controls & create CTA | `"My Collections"` + `"Recently Updated"` sort dropdown + `[grid\|list]` toggle + full-width `"+ Create Collection"` primary button | `"My Collections"` + count pill `"8"` + `"+ New"` small pill + `[grid\|list]` toggle (no sort dropdown, no full-width button) | **Merged Light base + Dark count pill.** Keep Light's sort dropdown, view toggle, and full-width `"Create Collection"` button; add Dark's non-conflicting count pill next to `"My Collections"`. Omit duplicate `"+ New"` pill. **NEEDS DECISION** (full-width `"Create Collection"` vs `"+ New"` pill). |
| 2 | S03 stats strip | `"COLLECTIONS / N Folders"` (olive tile) + `"SAVED ITEMS / N Items"` (sand tile) | `"COLLECTIONS / N Folders"` + `"ITEMS / N Saved"` (both olive tiles) | **Light copy & sand tint** for the second tile (`thumbnailSandBg` / `thumbnailSandFg`). |
| 3 | S03 card cover & copy | Cover box with mini preview + `"N items"` pill bottom-right; `"Useful tools and materials."`; divider above `schedule` footer | Cover box with stacked/paired tiles + `"N items"` pill bottom-left; `"Useful tools & materials."`; no divider above footer | **Light structure & copy** (`"Useful tools and materials."`, bottom-right pill, divider above `schedule` footer). |
| 4 | S03 / S04 bottom nav | S03 Light: no pill behind selected icon; S04 Light/Dark: `primaryContainer` pill behind selected icon | S03 Dark: `primaryContainer` pill behind selected icon | **Use `AppBottomNav` without pill** across all tabs and S04/S05 for consistency with B1 S01/S02 and S05 HTML. |
| 5 | S04 top bar & cover card | Top bar on `surface` with `20px` bold title; cover card has hairline divider above `"Add Content"` + `"Share"` | Top bar on `background` with `18px` bold title; no divider above buttons | **Light structure** (`surface` top bar, `20px` bold title, divider above cover actions). |
| 6 | S04 filter chips & row layout | `"All"` has `done` icon, other chips text-only; rows put `TypeBadge` above title on `48px` tile | `"All"` has `check` icon + container tint; rows put `TypeBadge` below title next to `"Source • Time"` | **Reuse `FilterChipBar`** (consistent 8 icon+label chips across S01/S02/S04); extend `SavedContentTile` with Light S04's `48px` tile + `"Source • Time"` metadata layout (`badgeAboveTitle`). |
| 7 | S04 contextual menu & empty state | Popover has `"ITEM OPTIONS"` header + divider; `"Empty State Reference Preview"` (`done`) | No `"ITEM OPTIONS"` header; `"Empty State Blueprint Reference"` (`check`) | **Light structure & copy** (`"ITEM OPTIONS"` header; real `EmptyState` shown when a collection has 0 items, no reference accordion on populated collections). |
| 8 | S08 sheet backdrop, placeholder & Cancel | Backdrop `"18 articles / ..."`; prefills `"Tokens, component specs, and pattern explorations."`; 6th icon `work`; **text-only `"Cancel"`** | Backdrop `"14 items / ..."`; prefills `"Foundations, atomic styles, and interaction states"`; 6th icon `business_center`; **outlined `"Cancel"`** | Live S03/S04 serves as backdrop with derived counts; fields start empty with Light placeholders; 6th icon `work`; **text-only `"Cancel"`** from Light (**NEEDS DECISION**: text vs outlined Cancel). |
| 9 | S05 Content Details | Tokens only (no structural differences; hero uses network `<img>` in HTML) | Identical structure | Single unified layout; hero uses local offline `ItemType` placeholder block (no network image). |

### Mockup count mismatches

- **Reading List**: S01/S03/S04 mockups show `12 items`, S08 light backdrop shows `18 articles`, S08 dark backdrop shows `14 items`. App derives count from `items.json` (`12 items` after adding 7 items to `col-reading-list`).
- **Inspiration**: S01/S03 show `8 items`, S08 light backdrop shows `12 visual notes`, S08 dark backdrop shows `22 items`. App derives `5 items`.
- **Work Resources**: S03 shows `10 items`, S06 shows `14 items saved`, S08 light shows `9 links`, S08 dark shows `7 items`. App derives `3 items`.
- **Watch Later**: S03 shows `7 items`, S08 light shows `9 videos`, S08 dark shows `5 items`. App derives `3 items`.
- **Total saved items**: S02/S03 light show `48 items`, S03 dark shows `48 Saved`. App derives `items.length` (`30 items` after B2 additions).
- **Total collections**: S03 shows `8 Folders` (`collections.length` = `8 Folders` after adding 1 collection, with `Flutter Notes` kept at `0 items`).

---

## B2 Commit 1 - `8e1d624` `feat(nav): add AppNavigator and shell tab notifier`

- **Files**: `lib/app/navigation/app_navigator.dart`, `lib/app/app_shell.dart`,
  `lib/features/home/presentation/home_screen.dart`,
  `lib/features/library/presentation/saved_screen.dart`,
  `android/app/src/main/AndroidManifest.xml`.
- **Decisions**: `AppShell` owns a single `ValueNotifier<int>` (`_tabIndex`)
  with `ValueListenableBuilder` and passes it down; `AppNavigator` exposes static
  push/sheet/tab-switch helpers (with temporary placeholders until S04/S08/S05
  are built in commits 5-7); enabled `android:enableOnBackInvokedCallback="true"`
  for Android 14+ predictive back.
- **Verified**: `flutter analyze` clean, `flutter test` 4/4, tested on Pixel 6
  Pro emulator in light and dark modes.

---

## B2 Commit 2 - `ad7db64` `feat(data): extend dummy data for collection and detail cases`

- **Files**: `lib/data/models/collection.dart`, `lib/data/models/saved_item.dart`,
  `lib/data/dummy/library_snapshot.dart`, `assets/dummy/collections.json`,
  `assets/dummy/items.json`, `docs/BUILD_LOG.md`.
- **Data**: 30 items covering all 7 `ItemType`s, 8 collections (with
  `col-reading-list` at 12 items so S04 scrolls, `col-flutter-notes` kept at 0
  items for the S04 empty state, `item-29` with a 94-character title, `item-19`/
  `item-22` with no tags, `item-13`/`item-22` unfiled).
- **Decisions**: added optional display-only `updatedAtLabel` on `Collection`
  and `savedDateLabel`/`dateAddedLabel` on `SavedItem` with defaults, plus
  `collectionById`, `itemById`, `itemsInCollection`, `previewItemsInCollection`
  helpers on `LibrarySnapshot` — all counts remain derived at runtime.
- **Verified**: `flutter analyze` clean, `flutter test` 4/4, verified on Pixel 6
  Pro emulator in light and dark modes (Home shows derived `12 items` on
  Reading List).

---

## B2 Commit 3 - `3c78314` `feat(ui): add shared widgets for collections, sheets and details`

- **Files**: `lib/core/constants/app_icons.dart`,
  `lib/core/constants/app_strings.dart`, `lib/core/theme/app_spacing.dart`,
  `lib/core/theme/app_typography.dart`, `lib/core/widgets/app_back_header.dart`,
  `lib/core/widgets/app_bottom_sheet.dart`,
  `lib/core/widgets/collection_card.dart`,
  `lib/core/widgets/collection_picker_row.dart`,
  `lib/core/widgets/empty_state.dart`, `lib/core/widgets/item_action_menu.dart`,
  `lib/core/widgets/primary_button.dart`,
  `lib/core/widgets/saved_content_tile.dart`,
  `lib/core/widgets/secondary_button.dart`, `lib/core/widgets/tag_chip.dart`,
  `lib/core/widgets/type_thumbnail.dart`,
  `lib/core/widgets/view_mode_toggle.dart`.
- **Decisions**: centralized collection & item-type icon mapping in `AppIcons`;
  extended `SavedContentTile` and `PrimaryButton` rather than duplicating
  cards/buttons; built `ItemActionMenu` as an anchored viewport-clamped
  popover dialog with 48dp minimum tap rows and `"ITEM OPTIONS"` header from
  Light S04.
- **Verified**: `flutter analyze` clean, `flutter test` 4/4, debug APK built and
  installed on Pixel 6 Pro emulator.

---

## B2 Commit 4 - `feat(collections): build collections screen UI (S03)`

- **Files**: `lib/features/collections/presentation/collections_screen.dart`,
  `lib/features/collections/presentation/widgets/collection_grid_card.dart`,
  `lib/features/collections/presentation/widgets/collection_stats_strip.dart`,
  `lib/features/collections/presentation/widgets/collections_section_controls.dart`,
  `lib/app/app_shell.dart`, `docs/BUILD_LOG.md`.
- **Structure**: merged Light+Dark layout (conflict rows 1-4): header + search +
  derived stats strip ("COLLECTIONS / N Folders", "SAVED ITEMS / N Items") +
  "My Collections" with Dark count pill + Light sort dropdown + view toggle +
  full-width "Create Collection" button; 2-column grid of collection cards
  (96px cover from up to 2 preview item type tiles, derived count pill,
  1-line description, divider, `schedule` relative time) with working grid/list
  switch; list mode reuses the B1 compact `CollectionCard`.
- **Deviations**: cover art is drawn from the first two items' type tiles (no
  exported photos, offline-first); "+ New" pill from Dark omitted (NEEDS
  DECISION, see conflict row 1); selected nav pill from 4.1 not added.
- **Verified**: `flutter analyze` clean, `flutter test` 4/4 passed.

---

## B2 Commit 5 - `feat(collections): build collection details screen UI (S04)`

- **Files**: `lib/features/collections/presentation/collection_details_screen.dart`,
  `lib/features/collections/presentation/widgets/collection_cover_card.dart`,
  `lib/features/collections/presentation/widgets/collection_items_toolbar.dart`,
  `lib/core/constants/app_strings.dart`, `lib/core/theme/app_typography.dart`,
  `docs/BUILD_LOG.md`.
- **Structure** [FROM HTML]: `AppBackHeader` (20px/700 title, `"N saved items"`
  derived subtitle, Go Pro) on `surface`; cover card (44px `primaryContainer`
  icon tile, 18px/600 name, derived `"N items • Updated recently"`, `more_vert`,
  description, divider, `"Add Content"` + `"Share"`); 12px-radius search field;
  shared `FilterChipBar`; toolbar `"Collection Items"` + derived pill,
  `"Recently Saved"`, grid/list toggle; 48px item rows with `TypeBadge` above
  title and `"Source • Time"` (Light layout) opening the anchored
  `ItemActionMenu` (`ITEM OPTIONS`) and highlighting the active row; bottom nav
  with Collections active.
- **Empty state**: `Flutter Notes` (0 items) shows the designed `EmptyState`
  (`folder_off`, `"Your collection is empty"`, `"Add Content"`). The mockup's
  collapsible "Empty State Reference Preview" wrapper is a design reference and
  is not built.
- **Deviations**: `AppSearchField` / `FilterChipBar` / `PrimaryButton` /
  `SecondaryButton` reuse their shared label sizes (12px mockup buttons render
  at 14px); grid toggle updates the selected state only because no grid layout
  exists in the S04 mockup; cover card description uses the collection's stored
  description.
- **Verified**: `flutter analyze` clean, `flutter test` 4/4 passed.

---

## B2 Commit 6 - `feat(collections): build create collection bottom sheet (S08)`

- **Files**: `lib/features/collections/presentation/create_collection_sheet.dart`,
  `docs/BUILD_LOG.md`.
- **Structure** [FROM HTML Light]: `AppBottomSheet` with drag handle, 18px/700
  title, 12px subtitle, close button; body capped at 65vh; "Collection Name *"
  field (`surfaceAlt`, 44px, folder icon), "Description (optional)" 2-line field,
  "Choose Collection Icon" 6-column picker (`AppIcons.collectionPickerKeys`,
  selected = `primaryContainer` + 2px primary ring + filled icon); text-only
  "Cancel" (Light) + primary "Create Collection".
- **Visual-only state**: selected icon key; both actions close the sheet and
  nothing is saved. Fields start empty; description placeholder from Light.
- **Deviations**: icon picker buttons are 48px tall (mockup 44px) to keep the
  48x48 tap-target rule; text-only Cancel chosen over Dark's outlined Cancel
  (NEEDS DECISION, conflict row 8).
- **Verified**: `flutter analyze` clean, `flutter test` 4/4 passed.

---

## B2 Commit 7 - `feat(item): build content details screen UI (S05)`

- **Files**: `lib/features/library/presentation/content_details_screen.dart`,
  `lib/features/library/presentation/widgets/content_preview_card.dart`,
  `lib/features/library/presentation/widgets/content_organization_card.dart`,
  `lib/features/library/presentation/widgets/content_more_info_card.dart`,
  `lib/features/library/presentation/widgets/content_quick_actions.dart`,
  `docs/BUILD_LOG.md`.
- **Structure** [FROM HTML]: `AppBackHeader` (17-18px/600 title, 11px
  subtitle); preview card (16:9 offline type placeholder with type badge
  overlay, source + primary dot + "Saved <time>", 18px/700 title max 2 lines,
  URL chip, description); action row ("Open Original", "Share", star, more);
  Organization card (collection picker, tag chips + Edit, saved date); More
  Information expandable card (Original URL, Content Type `(Auto-detected)`,
  Date Added, Last Updated, Source); quick-actions row with Delete; bottom nav
  with Saved active (as in mockup).
- **Visual-only state**: More Information expand/collapse. Favorite, Share,
  Open Original, collection/tag edit, Delete and `more_vert` are `TODO(logic)`
  or the shared `ItemActionMenu`.
- **Deviations**: hero image is drawn locally (no network image, airplane-mode
  safe); header title uses `headlineSm` (18px/600) for both themes.
- **Verified**: `flutter analyze` clean, `flutter test` 4/4 passed.

---

## B2 Commit 8 - `feat(nav): wire S01/S02/S03 to S04, S05 and S08`

- **Files**: `lib/app/navigation/app_navigator.dart`,
  `lib/features/home/presentation/home_screen.dart`,
  `lib/features/library/presentation/saved_screen.dart`,
  `lib/features/library/presentation/widgets/saved_list_toolbar.dart`,
  `docs/BUILD_LOG.md`.
- **Real transitions**: `AppNavigator.openCollection` -> S04,
  `openItem` -> S05, `showCreateCollectionSheet` -> S08 modal sheet,
  `switchTab` -> pop to shell + select tab. Wired S01 (item row -> S05,
  collection card -> S04, both "See All" buttons -> Saved/Collections tabs,
  row `more_vert` -> `ItemActionMenu`), S02 (row -> S05, row `more_vert` ->
  `ItemActionMenu`), S03 (collection cards -> S04, "Create Collection" -> S08).
- **Still TODO(logic)**: Go Pro (S10), search (S07), filter button, sort
  menus, Home "Save New Content" (S06), S02 view-mode switch, S03 collection
  `more_vert`, S04 cover `more_vert` / "Add Content" / "Share".
- **Copy fix**: S02 view-toggle tooltip said "Recently Saved"; now uses
  `collectionsListViewTooltip` ("List view").
- **Verified**: `flutter analyze` clean, `flutter test` 14/14 passed.

---

## B2 Commit 9 - `test: add S03/S04/S08/S05 widget tests and overflow fixes`

- **Files**: `test/widget_test.dart`,
  `lib/features/collections/presentation/widgets/collections_section_controls.dart`,
  `lib/features/collections/presentation/widgets/collection_items_toolbar.dart`,
  `lib/features/collections/presentation/create_collection_sheet.dart`,
  `lib/features/library/presentation/content_details_screen.dart`,
  `lib/features/library/presentation/widgets/content_organization_card.dart`,
  `docs/BUILD_LOG.md`.
- **Overflow fixes found by the new tests**: S03 and S04 sort controls now
  shrink/ellipsize instead of overflowing at narrow widths (test font is wider
  than Inter); S04 organization header subtitle is flexible; S05 action row
  stacks "Open Original" above Share/star/more when width <= 320dp or text
  scale > 1.1; S08 description label row wraps safely.
- **Tests (14, all pass)**: B1 smoke tests kept; S03 tab + light/dark; S04
  populated light/dark (`Reading List`, 12 items); S04 empty state light/dark
  (`Flutter Notes`); S08 sheet light/dark; S05 light/dark + More Information
  expands; row tap opens S05; S03 "Create Collection" opens S08 and "Cancel"
  closes it; no-overflow matrix for all B2 screens at 360x640, 412x915,
  411x851, scale 1.0 and 1.3.
- **Device check**: release APK (46.2 MB) installed on Pixel 6 Pro emulator.
  Viewed light and dark screenshots of S03, S04 (populated), S04 empty
  (`Flutter Notes`), S05 and S08; 720x1280 @ 320dpi / font_scale 1.3 check of
  S03 showed no overflow.
- **Final state**: `flutter analyze` -> No issues found; `flutter test` -> 14/14
  passed.
---

## Batch 3 - Save (S06), Search (S07), Settings (S09), Subscription (S10)

### Pre-flight findings

- `ui/b2-collections-details` was clean, merged into `main` with `--no-ff`
  (`8c5c92b` `"merge: B2 collections, details and sheets UI"`), and branch
  `ui/b3-save-search-settings-pro` was created from `main`.
- `flutter analyze` (0 issues) and `flutter test` (14/14) passed before any
  edits.
- Screen IDs/names match `MOCKUP.md` section 2: S06 Save New Content, S07
  Search, S09 Settings, S10 Subscription / "Go Pro".
- `assets/web-pocket.png` is untracked, 1254x1254 RGB PNG, 817 KB (837,017
  bytes). It shows a rounded yellow bookmark with a smile and a white/pink
  chain link on a blue shadow: it looks like an app icon/logo, not a mockup
  screen. It was not committed, moved or deleted.
- Predictive back: `android/app/src/main/AndroidManifest.xml` already sets
  `android:enableOnBackInvokedCallback="true"` (from B2 commit 1). New
  screens are pushed with `MaterialPageRoute`, so the platform back gesture
  and the system back button pop normally. No manifest change was needed.
- S09 replaces the Settings tab placeholder; S07 is a pushed route with an
  INVENTED back arrow (the mockup draws no entry or exit affordance).

### Light/Dark conflicts (B3)

Rule: use the more complete variant as the single structure for both themes,
take copy from Light when only text differs, and add non-conflicting elements
from Dark.

| # | Screen | Light | Dark | Decision |
|---|--------|-------|------|----------|
| 1 | S06 header / Go Pro | header on page background, Go Pro `primaryContainer` + `primary` icon | header on page background, Go Pro `#2A3320` bg + `#E1B66E` icon | **Light base** via shared `ProChip` tokens (`primaryContainer` / `primary`). `#2A3320` is not in the token table and is not added. |
| 2 | S06 segmented type selector | selected = `primary` fill + white label | selected = `primaryContainer` fill + `primary` border/label | **Light base**: selected segment = `primary` + `onPrimary` in both themes. |
| 3 | S06 switch / tag chips | switch on = `primary` track + white thumb; chips `surfaceAlt` | dark switch on = `primaryContainer` track + `primary` thumb; chips `surfaceAlt` | **Shared `AppSwitch`** tokens: on = `primary` track + `onPrimary` thumb; off = `border` track + `surface` thumb. Tags use shared `TagChip`. |
| 4 | S07 layout & chips | identical structure; selected "All" pill = olive fill | identical structure; selected pill = sage fill, dark label | **Theme tokens only** (`primary` + `onPrimary`). |
| 5 | S09 header Go Pro | soft chip: `surfaceAlt` bg, `border`, 13px label | same HTML; dark PNG wraps label to two lines | **Single line enforced** with `soft: true` `ProChip` (`maxLines: 1`, `softWrap: false`). Dark wrap is a render bug, not copied. |
| 6 | S09 subtitles | fuller copy ("Choose how the application looks.") | truncated in dark render ("Choose how the applic...") | **Light copy**, one-line with ellipsis in both themes. |
| 7 | S09 bottom nav overlap | content ends above nav | nav overlaps the last section in the dark render | **Light behavior**: content has 80px bottom clearance. Dark overlap is a bug, not copied. |
| 8 | S09 title/subtitle | title 26px/700, subtitle 13px | same | Both themes use `screenTitleBold` + `screenSubtitleLarge` on S09 only. |
| 9 | S10 page frame | inside a rounded 32px device shell on `#ECEAE2` | nearly full-bleed on `#0D0F0C` | **Deviation**: device shell and page backdrop are presentation-only; the screen is full-bleed like every other screen. |
| 10 | S10 selected plan card & accents | selected card `surface`; popular pill white text; Continue white text; benefit tiles `primaryContainer/70` | selected card `surfaceAlt`; popular/Continue `#171914` text | **Light base + tokens**: selected card `surface` with 2px `primary` border; pill/Continue use `onPrimary`; benefit tiles use `primaryContainer`. |
| 11 | S10 hero emblem border | `primary/20` | `primary/30` | Use `primary/20` in both (Light base). |

### NEEDS DECISION (B3)

- **Free vs Pro limits are undefined.** The mockup only says "More Room for
  Your Library" / "More flexibility"; no numbers exist anywhere. S10 shows
  exactly the mockup copy; no limits were invented.
- **Prices are dummy placeholders.** `DummyPricing` uses obviously fake
  `X.XX` values (replacing the mockup's `[Yearly Price]` / `[Monthly Price]`
  text) and is marked "DUMMY PRICES" — replace with Google Play Billing at
  runtime.
- **S09 footer copy.** The mockup footer says "Digital Content Vault • Build
  142" while the app is "Web Pocket". Kept the exact mockup copy in
  `SettingsSnapshot.footerLabel`; likely wants a rename decision.
- **S06 exit affordance.** The navigation map lists "S06 -> back arrow ->
  S01", but neither S06 render nor HTML draws a back arrow. Built without a
  back arrow (system back and the Home tab exit); flagged for a decision.
- **S07 scope.** `openSearch(scopeCollectionId:)` is accepted but ignored
  visually: the mockup shows no scope indicator on S07.

### INVENTED items/states (B3)

- **S07 back arrow**: a 48px back button row above the search field (the
  mockup has no route in or out).
- **S07 filter accordion expand/collapse**: the HTML `<details>` is closed in
  the PNG; built as an expandable visual-only reference (tap header or tune
  icon to open). Selected filter chips inside are visual state only; Clear
  and Apply are `TODO(logic)` stubs.
- **S07 clear button**: clears the field text only (visual state); results
  stay the static designed list.
- **S06 Note/Custom segments**: switch selection only; the Link form stays.
- **S06 tag removal**: updates the local chip list (visual state only).
- **S09 notifications switch**: visual state only; not linked to the theme
  and not persisted. Theme rows never change `ThemeMode` (stays `system`).
- **S06/S07/S09/S10 loading**: the shared `FutureBuilder` spinner while dummy
  JSON loads (same as B1/B2; not designed).

### B3 Commit 1 - `fce2d9f` `feat(nav): add routes for save, search and subscription`

- **Files**: `lib/app/navigation/app_navigator.dart`,
  `lib/features/save/presentation/save_content_screen.dart` (stub),
  `lib/features/search/presentation/search_screen.dart` (stub),
  `lib/features/pro/presentation/subscription_screen.dart` (stub).
- **Decisions**: added `openSaveContent(context, {preselectedCollectionId,
  tabIndex})`, `openSearch(context, {scopeCollectionId, tabIndex})` and
  `openSubscription(context)` as `MaterialPageRoute` pushes; optional
  `tabIndex` follows the existing `openCollection`/`openItem` pattern so
  pushed screens can switch shell tabs. Stub screens were added so the
  routes compile before their screen commits.
- **Verified**: analyze clean, tests 14/14, release APK installed on Pixel 6
  Pro emulator, light and dark.

### B3 Commit 2 - `bc39d31` `feat(data): add dummy data for search, settings and pricing`

- **Files**: `lib/data/dummy/dummy_search.dart`,
  `lib/data/dummy/settings_snapshot.dart`, `lib/data/dummy/dummy_pricing.dart`.
- **Data**: `DummySearch` holds initial query `design`, recent searches,
  suggested tag ids/types and result ids (`item-01`, `item-12`..`item-16`
  from `items.json`); `SettingsSnapshot.dummy` holds the mockup's static
  storage/version/footer strings; `DummyPricing` holds plan ids and fake
  `X.XX` prices with the required "DUMMY PRICES" header comment. No counts
  are stored; collection/item counts stay derived.
- **Verified**: analyze clean, tests 14/14, release APK installed and run in
  light and dark.

### B3 Commit 3 - `722ee82` `feat(ui): add shared widgets for forms, settings and plan cards`

- **Files**: `lib/core/constants/app_icons.dart`,
  `lib/core/constants/app_strings.dart`, `lib/core/theme/app_typography.dart`,
  `lib/core/theme/app_spacing.dart`, `lib/core/widgets/app_switch.dart`,
  `lib/core/widgets/app_text_field.dart`, `lib/core/widgets/pro_chip.dart`,
  `lib/core/widgets/app_back_header.dart`,
  `lib/core/widgets/screen_header.dart`,
  `lib/core/widgets/filter_chip_bar.dart`, `lib/core/widgets/type_badge.dart`.
- **Decisions**: new icons mapped in `AppIcons` only (`folder_managed` ->
  `Icons.folder_special`, `hard_drive` -> `Icons.sd_storage_outlined`);
  added type/spacing tokens for all new sizes; `ProChip(soft: true)` for S09;
  `AppBackHeader(showBack: false)` for S06; `ScreenHeader` bold/large
  subtitle/soft chip flags for S09; `FilterChipBar` pill + check variant for
  S07; `TypeBadge.shortLabelFor` for S07's singular "Image"; `AppSwitch` and
  `AppTextField` as shared token-driven primitives.
- **Verified**: analyze clean (after fixing two icon names), tests 14/14,
  release APK installed and run in light and dark.

### B3 Commit 4 - `feat(save): build save new content screen UI (S06)`

- **Files**: `lib/features/save/presentation/save_content_screen.dart`,
  `lib/features/save/presentation/widgets/save_type_selector.dart`,
  `save_link_card.dart`, `save_content_type_section.dart`,
  `save_details_section.dart`, `save_collection_section.dart`,
  `save_options_card.dart`, `docs/BUILD_LOG.md`.
- **Structure** [FROM HTML Light]: header (20/700 "Save Content", 12px
  subtitle, Go Pro, page background, no back arrow); "WHAT WOULD YOU LIKE TO
  SAVE?" + 3-segment Link/Note/Custom selector; "Add a Link" card
  (`surface`, 16 radius, 16 padding) with URL field (`surfaceAlt`, 50px) and
  Paste button, "Paste from Clipboard" + helper; Content Type select row
  (`Automatic` + "Article / Guide" badge + caption); Additional Details
  (TITLE input 48px, DESCRIPTION 2-line textarea); Save To Collection row
  (52px, 32px `primaryContainer` folder tile, derived "N items saved",
  `unfold_more`) + "+ Create Collection" opening S08; Additional Options card
  (favorite switch ON, Tags chips `#Design` `#Tokens` + "Add Tag"); Save to
  Library button (52px, `bookmark`); bottom nav with Home active. The form
  starts populated with the mockup's values.
- **States**: Link form populated; favorite ON; selected segment, switch and
  removed tags are visual state only. "Save to Library" pops. All other taps
  are `TODO(logic)`; "Create Collection" opens S08.
- **Deviations**: segment buttons are 48px (mockup 40px) for the 48dp tap
  target; Save button uses the shared 14/500 button label (mockup 15/700);
  "items saved" count is derived (`3 items saved`, mockup says 14); subtitle
  uses the shared 11px meta style (mockup 12px); tag chips use the shared
  `TagChip` (12px mockup); header has no back arrow (see NEEDS DECISION).
- **Keyboard**: `resizeToAvoidBottomInset` + scrollable body +
  `keyboardDismissBehavior.onDrag`.
- **Verified**: analyze clean, tests 14/14, release APK installed; S06
  viewed on Pixel 6 Pro emulator in light and dark (top and bottom of the
  scroll, derived count, tags, switch).
### B3 Commit 5 - `feat(search): build search screen UI (S07)`

- **Files**: `lib/features/search/presentation/search_screen.dart`,
  `lib/features/search/presentation/widgets/search_input_field.dart`,
  `search_result_tile.dart`, `search_filter_accordion.dart`,
  `lib/core/theme/app_typography.dart` (`searchInput` 15/500 token),
  `docs/BUILD_LOG.md`.
- **Structure** [FROM HTML Light]: INVENTED back arrow row; 48px search field
  (`surface`, 12 radius, leading `search` 22px, editable text with initial
  "design", clear `cancel` 18px, 1px 16px divider, tinted `tune` button on a
  `primaryContainer` 8px square); pill chip row from the shared
  `FilterChipBar` (pill, no icons, `check` on selected, edge-to-edge scroll
  with 20px left inset) with 8 chips; six 12-radius result cards (40px
  `surfaceAlt` tile, 22px type icon, 14/600 title, 10px uppercase
  `primaryContainer` badge, 12px source) using the static
  `DummySearch.resultItemIds` (`item-01`, `item-12`..`item-16`); divider and
  "Filter Interaction Reference" accordion card (CONTENT TYPE, DATE SAVED,
  COLLECTION chips; Clear/Apply) — the accordion content comes from the HTML
  `<details>`.
- **States**: active query "design" with six results and the accordion. The
  accordion is INVENTED as an expandable visual state (closed in the PNG).
  Chips in the header and inside the accordion hold visual selection only.
  Clear clears the field text only; results do not change. Tapping a result
  opens S05 (real). Clear/Apply are `TODO(logic)`.
- **Scope**: `scopeCollectionId` is accepted but not rendered (no scope
  indicator in the mockup).
- **Deviations**: result 1 uses the existing dummy title "Minimal Workspace
  Inspiration" (mockup says "Minimal Workspace Design Inspiration"); result
  icons use the centralized `AppIcons.forItemType` approximations; search
  field icon buttons are 40-44px inside the 48px field (mockup ~28-36px) for
  tap targets; compact accordion chips and Clear/Apply keep the mockup's
  compact height (below 48dp) so the card does not wrap differently; pill
  chips are 32px (mockup ~30px).
- **Verified**: analyze clean, tests 14/14, release APK installed; S07 viewed
  on Pixel 6 Pro emulator in light and dark, collapsed and expanded
  accordion; result tap opened S05.
### B3 Commit 6 - `feat(settings): build settings screen UI (S09)`

- **Files**: `lib/features/settings/presentation/settings_screen.dart`,
  `lib/features/settings/presentation/widgets/settings_tile.dart`,
  `lib/features/settings/presentation/widgets/settings_section.dart`,
  `lib/app/app_shell.dart`, `test/widget_test.dart` (tab-switch assertion
  updated from "Coming soon" to "Customize your experience."),
  deleted `lib/features/placeholders/tab_placeholder_screen.dart` (no other
  references), `docs/BUILD_LOG.md`.
- **Structure** [FROM HTML Light]: 26/700 "Settings" + 13px "Customize your
  experience." + soft `surfaceAlt` Go Pro chip (single-line; opens S10);
  sections APPEARANCE (Theme with "System Default", App Appearance), DATA &
  STORAGE (Backup & Restore, Import Content, Export Content, Storage
  Management "38.4 MB", Clear Cache "14.2 MB"), PRIVACY & SECURITY (Privacy,
  Permissions, Data Management), NOTIFICATIONS (Notifications + switch ON),
  SUPPORT & INFORMATION (Help & Support, Send Feedback, Rate This App, About
  "Version 1.0.0"); centered footer "Digital Content Vault • Build 142" from
  `SettingsSnapshot.dummy`. Grouped 16px-radius `surface` cards with hairline
  dividers, 36px `surfaceAlt` icon tiles, 14/600 titles, 12px truncated
  subtitles, trailing values and `chevron_right`.
- **Visual state**: notification switch only. Theme rows are `TODO(logic)`
  and never touch `ThemeMode.system`.
- **Deviations**: icon approximations via `AppIcons` (`mop` ->
  `Icons.cleaning_services_outlined`, `hard_drive` ->
  `Icons.sd_storage_outlined`, `database` -> `Icons.storage_outlined`,
  `drive_file_move` -> `Icons.drive_file_move`, `support_agent`/`chat`/
  `star`/`info` outlined approximations); some long subtitles ellipsize at
  411dp (same as the dark render; copy stays the full Light copy).
- **Verified**: analyze clean, tests 14/14, release APK installed; Settings
  tab viewed on Pixel 6 Pro emulator in light and dark (top and bottom
  sections, switch visual state, footer, single-line Go Pro chip).
### B3 Commit 7 - `feat(pro): build subscription screen UI (S10)`

- **Files**: `lib/features/pro/presentation/subscription_screen.dart`,
  `lib/features/pro/presentation/widgets/benefit_row.dart`,
  `lib/features/pro/presentation/widgets/plan_option_card.dart`,
  `lib/core/constants/app_strings.dart` (`proBullet`),
  `docs/BUILD_LOG.md`.
- **Structure** [FROM HTML Light]: header row with 24px `arrow_back` back
  button and "Restore Purchases" 14/600 primary text button; hero emblem
  (64px `primaryContainer` 16-radius tile, 30px `workspace_premium`, primary
  dot with 2px background ring); 24/700 centered "Get More From Your
  Library" + 14px subtitle max 300px; "YOUR PRO BENEFITS" card with three
  benefit rows (`folder_special`, `auto_stories`, `handyman` approximations)
  and dividers; "CHOOSE YOUR PLAN" + "Cancel anytime"; Yearly card selected
  by default with 2px `primary` border, radio dot, "Yearly • Every year",
  "Billed annually", price, "Google Play" and "POPULAR" pill; Monthly card
  with 1px border; 48px "Continue →" button with 16px radius and 16/600
  label; `verified_user` billing note; divider; auto-renewal note max 320px;
  underlined "Terms of Service • Privacy Policy" links. Prices come from
  `DummyPricing` (`X.XX`).
- **States**: yearly selected by default; selecting Monthly updates the
  visual radio/border only. Back pops. Restore, Continue, Terms and Privacy
  are `TODO(logic)` stubs.
- **Deviations**: full-bleed page (mockup's rounded device shell and
  `#ECEAE2`/`#0D0F0C` backdrops are presentation only); `X.XX` dummy prices
  replace `[Yearly Price]` / `[Monthly Price]`; `folder_managed` ->
  `Icons.folder_special`; "Restore Purchases" is a 44px-min text button;
  legal links are 40px-high text buttons.
- **Verified**: analyze clean, tests 14/14, release APK installed; S10
  viewed on Pixel 6 Pro emulator in light (top and bottom) and dark.
### B3 Commit 8 - `feat(nav): wire go-pro, search and save entry points`

- **Files**: `lib/features/home/presentation/home_screen.dart`,
  `lib/features/library/presentation/saved_screen.dart`,
  `lib/features/collections/presentation/collections_screen.dart`,
  `lib/features/collections/presentation/collection_details_screen.dart`,
  `lib/features/library/presentation/content_details_screen.dart`,
  `docs/BUILD_LOG.md`.
- **Real transitions wired**:
  - Go Pro chip on S01, S02, S03, S04, S05 (S06 and S09 were wired when
    those screens were built) -> S10 `openSubscription`.
  - Search field on S01 (`tabIndex`), S02 (`tabIndex`), S03 (`tabIndex`) ->
    S07 `openSearch`; S04 search field -> S07 with `scopeCollectionId`
    (scope not rendered, see NEEDS DECISION).
  - "Save New Content" on S01 -> S06 `openSaveContent(tabIndex)`; S04
    "Add Content" and the S04 empty-state "Add Content" -> S06 with
    `preselectedCollectionId: collection.id` (S06 shows the collection name
    and its derived "N items saved").
  - S06 "Create Collection" -> S08 (already wired in S06); S07 result row ->
    S05; S10 back arrow and S07 invented back arrow pop; S09 rows except Go
    Pro remain `TODO(logic)`.
- **Still `TODO(logic)`**: filter/sort controls on S01/S02/S03/S04, S04
  collection `more_vert` and "Share", item action menu rows, S05 Open
  Original/Share/favorite/collection picker/tag edit/Delete, S06
  Paste/Paste from Clipboard/Content Type/Paste URL/Tag picker/collection
  picker and Save-to-Library save logic, S07 Clear/Apply filters, S09 all
  rows except Go Pro, S10 Restore/Continue/Terms/Privacy, S08 create-save.
- **Verified on Pixel 6 Pro emulator**: Home Go Pro -> S10 -> back; Home
  search -> S07 -> back; Home Save -> S06 -> back; S04 Add Content -> S06
  with "Reading List / 12 items saved"; S04 search -> S07; S01/S02
  screenshots in light and dark after wiring.
- **Regression pass (360x640dp @ font scale 1.3, 720x1280 @ 320dpi)**:
  S05 and S08 screenshots show no overflow; S04 item action menu opens and
  fits; S06 URL field and S07 search field stay above the soft keyboard with
  no layout jump; airplane mode enabled and every screen S01-S10 opened
  offline (no errors, all screens rendered); emulator restored to
  1440x3120 @ 560dpi, font_scale 1.0, night no, airplane mode off after.
  No B1/B2 bug found, so no `fix(...)` commit was needed.
### B3 Fix - `fix(pro): keep restore purchases label from overflowing header`

- **Found by**: commit-9 overflow matrix test. At 360x640dp and text scale 1.3
  the S10 header row (back button + `Spacer` + "Restore Purchases"
  `TextButton`) overflowed by 47px on the right with the wide test font.
  With the real Inter font the row fit on the emulator, but it had no room
  to shrink.
- **Files**: `lib/features/pro/presentation/subscription_screen.dart`,
  `docs/BUILD_LOG.md`.
- **Change**: replaced `Spacer()` with `SizedBox(AppSpacing.sm)` +
  `Expanded(Align(centerRight))` and set `maxLines: 1` +
  `overflow: TextOverflow.ellipsis` on the label. No visual change at
  default scale.
- **Why a separate commit**: commit 8 was already committed; this is a
  regression found by the new tests, so it is logged as a `fix(...)` commit.
### B3 Commit 9 - `test: add B3 screen tests and update build log`

- **Files**: `test/widget_test.dart`, `docs/BUILD_LOG.md`.
- **Added 6 widget tests** (suite now 20 tests; `flutter analyze` clean,
  20/20 pass):
  1. B3 screens build in light and dark: S06, S07, S09, S10.
  2. S06 opens from S01 (default collection Work Resources) and from S04
     "Add Content" (Reading List, "12 items saved"); "Save to Library" closes
     S06.
  3. S07 opens from S01, S02 and S03; the invented back arrow returns.
  4. Every Go Pro chip (S01, S02, S03, S04, S05, S06, S09) opens S10; back
     returns to the same screen.
  5. S07 filter accordion expands, chip tap is visual only; S10 plan
     selection changes (yearly -> monthly) without error.
  6. B3 no-overflow matrix: 360x640, 412x915, 411x851 at text scale 1.0 and
     1.3 for S06, S07, S09, S10.
- **Final APK smoke (after fix commit)**: release APK 46.6MB installed on
  Pixel 6 Pro (1440x3120 @ 560dpi = 411dp), launch, Home light + dark, then
  Go Pro chip opened S10 in light and dark; "Restore Purchases" header row
  fits, no overflow; emulator restored to default size/density, font scale
  1.0, night no.
- **Restyle-readiness audit (B3 final state, read-only grep of `lib/`)**:
  - Raw colours outside `lib/core/theme/`: 6 lines in 4 files. 5 are
    `Colors.transparent` (item_action_menu.dart:41, view_mode_toggle.dart:78,
    plan_option_card.dart:52, save_type_selector.dart:101 and :112). 1 is a
    raw shadow colour: `Color(0x28000000)` at item_action_menu.dart:80.
  - Radii outside theme: 12 `Radius.circular(...)` lines in 12 files
    (app_bottom_sheet 28, tag_chip 6, type_badge 4, view_mode_toggle 6,
    saved_list_toolbar 999, save_content_type_section 4,
    search_filter_accordion 241/244 = 4, search_result_tile 77 = 4, plus 4
    lines that pass an `AppRadii` value or parameter through). These should
    become `AppRadii` tokens in the next pass.
  - `fontSize:` outside theme: 0.
  - Numeric `EdgeInsets` literals outside theme: 52 lines in 33 files
    (15 core widgets, 18 feature files; highest: search_filter_accordion 5,
    subscription_screen 5, save_* widgets 8).
  - Raw `Icons.*` / `IconData(` in features: 30 lines, all in B1/B2 files
    (collections, home, library). B3 screens use `AppIcons` only.
  - `lib/core/theme/app_colors.dart` holds 49 raw `Color(0x...)` values (the
    token source, expected).
- **`TODO(logic)` count**: 58 markers in 15 files (item_action_menu 6,
  settings_screen 15, content_details_screen 7, save_content_screen 7,
  subscription_screen 5, collection_details_screen 4, collections_screen 3,
  saved_screen 3, home_screen 1, search_screen 2, create_collection_sheet 1,
  save widget files 3, search_filter_accordion 1).
## B4 - Tokens and restyle prep (branch `ui/b4-tokens-restyle-prep`)

### Step 0 - pre-flight

- B3 branch clean (only untracked `assets/web-pocket.png`). Merged into
  `main` with `--no-ff`: `00399b1` "merge: B3 save, search, settings and
  subscription UI". Branch `ui/b4-tokens-restyle-prep` created from `main`.
- Baseline: `flutter analyze` clean, 20/20 tests pass.
- Baseline screenshots: 18 views (S01-S07, S09, S10 in light and dark) at
  1440x3120 @ 560dpi (411dp), saved in `docs/restyle_previews/baseline/`
  (4.9 MB, under the 5 MB limit, committed).
- S10 header fix re-checked at 360x640dp, font scale 1.3: "Restore
  Purchases" fits on one line, no overflow. Emulator reset afterwards.
- Pixel diff method: Python + Pillow (installed in the user site, outside
  the repo). Compares the app area only (crop y 140..2940) so the status
  bar clock and the system navigation bar are excluded.

### B4 Commit 0 - `docs(previews): add restyle baseline screenshots`

- **Files**: `docs/restyle_previews/baseline/*.png` (18 images),
  `docs/BUILD_LOG.md`.
- **Note**: baseline images are the "before" reference for the pixel diffs
  of commits 1 and 2.

### B4 Commit 1 - `refactor(theme): tokenize remaining radius and spacing literals`

- **Files**: `lib/core/theme/app_spacing.dart`, `lib/core/theme/app_colors.dart`,
  `lib/core/widgets/*.dart`, `lib/features/**` (30 files), `docs/BUILD_LOG.md`.
- **Tokens added (exact values, no visual change)**:
  - `AppSpacing`: `x2=2, x3=3, x5=5, x6=6, x10=10, x14=14, x26=26`.
  - `AppRadii`: `tiny=4, xs=6, sheet=28` plus `tinyRadius`, `xsRadius`,
    `sheetRadius` and `all(value)` for caller-passed radii.
  - `AppColors.transparent = Color(0x00000000)` replaces the 5
    `Colors.transparent` uses (all are Material widget style/barrier values).
  - `AppElevation.menuShadow = Color(0x28000000)` replaces the raw shadow
    color in `item_action_menu.dart`.
- **Result**: 52 numeric `EdgeInsets` and 12 `Radius.circular` literals
  outside `lib/core/theme/` now use tokens.
- **Pixel diff**: 18/18 views IDENTICAL (Pillow, app area crop).
- **Verification**: analyze clean, 20/20 tests pass, emulator light + dark.
### B4 Commit 2 - `refactor(icons): move raw icon usage into AppIcons`

- **Files**: `lib/core/constants/app_icons.dart`, `lib/core/widgets/*.dart`,
  `lib/features/**` (26 files), `docs/BUILD_LOG.md`.
- **Change**: every raw `Icons.*` in `lib/core/widgets/` and `lib/features/`
  now goes through `AppIcons` (same glyphs). Added 24 constants: folderOff,
  keyboardArrowDown, moreVert, share, schedule, bookmarkBorder, openInNew,
  calendarToday, deleteOutline, viewList, gridView, edit, folderDelete, home,
  homeFilled, folderFilled, settingsOutlined, settings, chatBubbleOutline,
  playCircleOutline, image, article, description, moreHoriz.
- **Result**: 0 raw `Icons.*` / `IconData(` outside `app_icons.dart`.
- **Pixel diff**: 18/18 views IDENTICAL (Pillow, app area crop).
- **Verification**: analyze clean, 20/20 tests pass, emulator light + dark.
### B4 Commit 3 - `fix(settings): replace footer copy and version label`

- **Files**: `lib/data/dummy/settings_snapshot.dart`,
  `lib/features/settings/presentation/settings_screen.dart`,
  `docs/BUILD_LOG.md`.
- **Decision applied (B3 NEEDS DECISION)**: the S09 footer no longer says
  "Digital Content Vault • Build 142". It now shows the app name plus the
  version placeholder from `SettingsSnapshot.dummy.versionLabel`:
  "Web Pocket • Version 1.0.0". The `footerLabel` field was removed from
  the snapshot so "Build 142" cannot come back.
- **Copy deviation (logged)**: footer text changed from the mockup copy to
  "Web Pocket • Version 1.0.0".
- **Verification**: analyze clean, 20/20 tests pass, emulator light + dark
  (S09 footer checked).
### B4 Commit 4 - `fix(save): add back arrow and remove default collection preselection`

- **Files**: `lib/features/save/presentation/save_content_screen.dart`,
  `lib/features/save/presentation/widgets/save_collection_section.dart`,
  `lib/core/constants/app_strings.dart`, `test/widget_test.dart`,
  `docs/BUILD_LOG.md`.
- **Decision applied (B3 NEEDS DECISION)**: S06 is a pushed route, so it now
  shows the back arrow (`AppBackHeader` default `showBack: true`). INVENTED
  (logged): the mockup has no back arrow on S06.
- **Decision applied**: S06 no longer preselects `col-work-resources` by
  default. Only S04 "Add Content" passes a collection id. With no
  preselection the picker row shows an empty state: "Select a collection" /
  "No collection selected" (new strings `saveCollectionEmptyTitle`,
  `saveCollectionEmptySubtitle`). Visual deviation from the mockup (which
  shows Work Resources selected) is logged.
- **Tests**: S06-from-S01 test now expects the empty state; S06-from-S04
  still expects "Reading List" and "12 items saved".
- **Verification**: analyze clean, 20/20 tests pass, emulator light + dark:
  back arrow visible, empty state shown, back arrow pops to Home.
### B4 Commit 5 - `feat(theme): add shape, elevation and motion tokens`

- **Files**: `lib/core/theme/app_spacing.dart`,
  `lib/core/theme/app_motion.dart` (new), `docs/BUILD_LOG.md`.
- **AppRadii (new shape language)**: `sm 8 -> 12`, `md 12 -> 20`
  (`cardRadius`), `lg 16 -> 24` (`largeCardRadius`), new `input = 16`
  (`inputRadius`), `sheet = 28` kept, `pill = 999` kept.
- **AppSpacing**: `primaryButtonHeight 48 -> 52`, `compactButtonHeight 44`
  kept; new `iconDefault = 24`, `navIndicatorWidth = 56`,
  `navIndicatorHeight = 28`.
- **AppElevation**: two-layer soft shadows `card`, `sheet`, `menu`,
  `floating` (light, all <= 10% alpha per layer) and empty dark variants
  `cardDark`, `sheetDark`, `menuDark`, `floatingDark` (dark relies on
  surface tone). Helpers: `appFocusBorder` (1.5dp primary),
  `appCardDecoration(context, ...)`, `appSheetDecoration(context)`.
- **AppMotion (new file)**: `fast 150ms`, `medium 200ms`, `slow 250ms`,
  `easeOut`, `pressedScale = 0.97`.
- **Verification**: analyze clean, 20/20 tests pass, emulator light + dark
  (S01 checked: larger corners and 52px pill-shaped buttons, no overflow).
### B4 Commit 6 - `feat(ui): restyle shared buttons, inputs, chips, cards, sheets and nav`

- **Files**: `lib/core/theme/app_theme.dart`, `lib/core/widgets/*.dart`,
  feature card widgets in `lib/features/**`, `docs/BUILD_LOG.md`.
- **Shape and component changes**:
  - Buttons: `PrimaryButton` is a pill (`StadiumBorder`), 52px tall (44
    compact), with a press scale (`AppMotion.pressedScale`, 150ms) and no
    ripple outside the pill. `SecondaryButton` is tonal `surfaceAlt` + pill.
    `IconActionButton` is circular (`pillRadius`) with `floating` shadow.
    Theme `filledButtonTheme`, `textButtonTheme`, `outlinedButtonTheme` all
    use `StadiumBorder`.
  - Inputs/search: `AppSearchField` defaults to a pill (`AppRadii.pill`),
    filled `surfaceAlt`, no border. `AppTextField` uses `inputRadius` (16),
    filled `surfaceAlt`, transparent when idle, 1.5dp primary outline on
    focus (`appFocusBorder`). `InputDecorationTheme` matches. Search input,
    content-type row and collection picker row use the same filled style.
  - Chips: `FilterChipBar` and accordion chips are pill shaped; selected =
    filled `primaryContainer` with `primary` label, unselected = filled
    `surfaceAlt`; 150ms color animation. `TagChip` and `TypeBadge` are pills.
    `SaveTypeSelector` segments are pills.
  - Cards and tiles: `appCardDecoration` replaces hard borders on cards with
    the two-layer `AppElevation.card` shadow (light) and no shadow (dark),
    and moves cards to 20/24 radius. Applied to home save card, collection
    cards, grid card, stats strip, settings sections, content cards, save
    cards, search result tile and accordion, S10 benefits and plan cards.
  - Sheets and menus: `AppBottomSheet` uses `appSheetDecoration` (28px top
    radius, soft top shadow in light, none in dark). `ItemActionMenu` uses
    20px radius + `AppElevation.menu` (light) / no shadow (dark).
  - Bottom navigation: token-driven `primaryContainer` indicator pill
    (`navIndicatorWidth 56`, `navIndicatorHeight 28`) behind the selected
    icon (150ms), 24dp icons; 4 tabs, labels, icons and order unchanged.
  - Motion: `AppSwitch` and `ViewModeToggle` use `AppMotion.fast`.
- **Deviation (logged)**: selected filter chips and accordion chips use
  `primaryContainer` + `primary` text per the B4 shape rule (was primary
  fill + `onPrimary` text); selected segment in the S06 type selector
  stays primary fill.
- **Verification**: analyze clean, 20/20 tests pass, emulator light + dark
  (18 views captured; S01, S03, S06, S10 inspected: pill buttons, soft
  shadows, pill chips/nav indicator, no overflow).
### B4 Commit 7 - `fix(ui): single-line sort and view toggle with expanded hit area`

- **Files**: `lib/core/widgets/view_mode_toggle.dart`,
  `lib/features/collections/presentation/widgets/collections_section_controls.dart`,
  `lib/features/collections/presentation/widgets/collection_items_toolbar.dart`,
  `lib/core/theme/app_spacing.dart`, `docs/BUILD_LOG.md`.
- **Changes**:
  - `ViewModeToggle`: compact visuals (40x32 pill segments) inside a
    48px-high hit area (hit zone extends 8dp above and below, 8dp outward on
    the outer edges).
  - S03 controls and S04 toolbar: `Wrap` replaced by a single `Row`:
    `Expanded` title group + sort `TextButton` (compact padding, label
    ellipsis) + toggle. Sort control is capped at
    `AppSpacing.sortControlMaxWidth = 132`, count pill at
    `AppSpacing.countPillMaxWidth = 72` so the title keeps space.
  - S05 action row: unchanged (falls back to stacked when width <= 320 or
    text scale > 1.1); default scale already shows the single row.
- **Verification**: analyze clean, 20/20 tests pass (overflow matrix passes
  at 360x640/412x915/411x851, scale 1.0 and 1.3). Emulator:
  - 411dp scale 1.0: S03 and S04 both single-line with full copy ("My
    Collections 8 Recently Updated [grid|list]" and "Collection Items 12
    items Recently Saved [grid|list]").
  - 360dp scale 1.0: single-line. S03 title truncates to "My Coll…" and
    S04 to "Collect…" because sort + toggle + copy do not fit 320dp.
    Deviation logged: the mockup does not show truncated toolbar titles.
### B4 Commit 8 - `feat(theme): add palette candidates and preview harness`

- **Files**: `lib/core/theme/palettes/app_palette.dart`,
  `lib/core/theme/palettes/candidate_a_colors.dart`,
  `lib/core/theme/palettes/candidate_b_colors.dart`,
  `lib/core/theme/palettes/candidate_c_colors.dart`,
  `lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart`,
  `lib/core/widgets/type_badge.dart`,
  `docs/restyle_previews/contrast_check.py`,
  `docs/restyle_previews/contrast_report.txt`,
  `docs/restyle_previews/CONTACT_SHEET.md`,
  `docs/restyle_previews/candidate_a|b|c/` (30 PNGs), `docs/BUILD_LOG.md`.
- **Changes**:
  - `AppColors` now carries 14 per-type badge colors (7 item types, bg+fg)
    for light and dark; current palette values are a 1:1 visual match to the
    previous two-tint badge logic in structure, but each type now has its own
    pair. `TypeBadge` switched from `olive/sand` to the per-type tokens.
  - `AppPalette.active` is the single selector constant. Default is
    `AppPaletteId.current` (olive/sand). `AppTheme.light/dark` read
    `AppPalette.light()/dark()`. Preview-only override:
    `--dart-define=APP_PALETTE=candidate_a|b|c`; not used at runtime by
    default.
  - Three complete light+dark candidates built with `copyWith` on the
    existing token names: A indigo/violet, B iOS-style blue, C warm
    coral/terracotta. Neutrals are non-green; dark themes use near-black
    backgrounds with lighter elevated surfaces; seven type badge pairs per
    theme.
  - `contrast_check.py` parses the Dart sources (current + 3 candidates) and
    prints WCAG ratios to `contrast_report.txt`. All candidate pairs pass
    (4.5:1 small text). The CURRENT light palette has two pre-existing
    failures: secondary text on background 4.26, chip text on chip bg 4.04.
    Current colors were NOT changed (default stays pixel-stable; listed under
    risks).
- **Preview captures**: `candidate_a/`, `candidate_b/`, `candidate_c/` each
  10 PNGs (S01, S03, S05, S06, S10 x light/dark) at 1440x3120 @ 560 dpi,
  release APK built with the dart-define, same emulator. Inspected: A S01
  light, S03 dark, S06 light; B S01 light, S10 dark; C S01 light, S05 dark.
  `CONTACT_SHEET.md` lists every image with a one-line description.
- **Verification**: `flutter analyze` clean, `flutter test` pass before
  candidate builds; each candidate release APK installed and captured. The
  app's default build (`AppPalette.active = current`) is unchanged from
  commit 7.
### B4 Commit 8b - `fix(ui): single-line S02 toolbar with capped count pill and sort control`

- **Files**: `lib/features/library/presentation/widgets/saved_list_toolbar.dart`.
- **Why**: the new all-screens overflow matrix (commit 9) found the S02
  toolbar still used the pre-B4 unconstrained sort `TextButton` and a
  non-shrinking count pill; with the wide test font it overflowed by 33px on
  the right at 360x640.
- **Fix**: same pattern as S03/S04: `ConstrainedBox` on the sort button
  (`AppSpacing.sortControlMaxWidth = 132`) with ellipsizing label, the count
  pill capped at `AppSpacing.countPillMaxWidth = 72` with ellipsis.
- **Verification**: matrix test passes; emulator at 360x640 shows
  "All Saved 30 items  Recently Saved v  [list icon]" on one line with full
  copy and no truncation (`/tmp/c9_s02_360_air.png`, airplane mode on).
### B4 Commit 9 - `test: extend overflow matrix to all screens and update build log`

- **Files**: `test/widget_test.dart`, `docs/BUILD_LOG.md`.
- **Changes**: new test `B4 all 10 screens do not overflow at required sizes
  and scales`: S01 Home, S02 Saved, S03 Collections, S04 (two collections:
  populated and empty), S05 (two items: long title and short), S06 Save,
  S07 Search, S08 Create Collection sheet, S09 Settings, S10 Subscription;
  3 surface sizes (360x640, 412x915, 411x851) x text scale 1.0 and 1.3 x
  light and dark = 144 pump-and-settle runs. Fails on any `FlutterError`
  including RenderFlex overflow.
- **Result**: 21/21 tests pass (`flutter test`, 46s), `flutter analyze` clean.
  The matrix caught the S02 toolbar overflow, fixed in commit 8b.
- **Emulator checks (release APK, default palette = current)**:
  - Airplane mode ON: app launches, Home/Saved/S03/S10 render from dummy
    assets, no network error surfaces (`/tmp/c9_s02_360_air.png` at 360x640).
  - Predictive back: manifest has
    `android:enableOnBackInvokedCallback="true"`; with gesture navigation on
    and scale 1.0, a left-edge back gesture from S05 returned to S02. Logcat:
    `CoreBackPreview ... mIsAnimationCallback=true` and
    `ShellBackPreview Received backNavigationInfo BackNavigationInfo{mType=
    TYPE_CALLBACK (4) ... mAnimationCallback=true}`. The in-app Android 14
    predictive-back preview animation was not visually inspected frame by
    frame.
  - S02 at 360x640 single line, full copy (see commit 8b).
- **Emulator state reset at end**: size/density reset (1440x3120 @ 560dpi),
  night mode `no`, airplane mode disabled, gesture overlay restored, font
  scale 1.0.
- **Final audit (grep over `lib/`, excluding `lib/core/theme/` and
  `lib/core/constants/app_icons.dart`)**:
  - literal `EdgeInsets.*` numbers: 0
  - `Radius.circular(` / `BorderRadius.circular(`: 0
  - raw `Color(0x` / `Colors.`: 0 (only `AppColors.transparent`)
  - raw `Icons.` / `IconData(`: 0
  - literal `fontSize:`: 0
  - blur (`BackdropFilter` / `ImageFilter.blur`): 0
  - Cupertino: 0
  - literal component `width:`/`height:`/`Size(`: 48 lines remain (e.g. drag
    handle 40x4, empty-state icon 56, menu width 224, icon wells 44, grid card
    extent 88, divider thickness 1, min button sizes 44x40). These are
    component geometry, not the forbidden token categories; left outside the
    theme on purpose.
  - files over ~300 lines: `app_strings.dart` 301, `app_typography.dart` 351,
    `subscription_screen.dart` 385 (all pre-existing).
- **Build log status**: B4 commits 0-9 logged (`2d78ab1`, `3d66732`,
  `dba50e5`, `a76089a`, `6acf2a8`, `55ea3da`, `efa3130`, `4375dab`,
  `1a9523f`, `eb0b9d4`, and this commit).
## B5 - Final palette, polish and visual QA

### B5 Commit 1 - `feat(theme): apply final blue palette and remove old palettes`

- **Files**: `lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart`,
  `lib/app/app.dart`, `lib/core/theme/palettes/*` (deleted),
  `docs/restyle_previews/contrast_check.py`,
  `docs/restyle_previews/contrast_report.txt`, `docs/BUILD_LOG.md`.
- **Changes**:
  - Final palette = candidate B (iOS-style blue): values are now directly in
    `AppColors.light` / `AppColors.dark`. Deleted `palettes/` (app_palette,
    candidate A, B, C) and removed `AppPaletteId`, `AppPalette.active` and the
    `APP_PALETTE` dart-define. Preview images in `docs/restyle_previews/`
    stay as history.
  - One color adjusted after the contrast check: light `textTertiary`
    `#7C7C86` -> `#6B6B75` (was 3.58:1 on `surfaceAlt` and 3.86:1 on
    `background`; now 4.57:1 and 4.93:1). All other hex values unchanged.
  - `AppTheme.overlayStyle(Brightness)` sets status bar (transparent, dark/light
    icons) and navigation bar (`background` color, matching icon brightness)
    from the palette; `AppBarTheme` uses it and `app.dart` wraps the app in
    `AnnotatedRegion<SystemUiOverlayStyle>` so tabs without an AppBar follow
    the theme too.
  - `contrast_check.py` reads only `app_colors.dart` light/dark. It now also
    measures `textTertiary`, hover button, error text, Go Pro chip (normal and
    S09 soft), POPULAR pill, selected nav indicator and tooltip.
- **Contrast result**: ALL CHECKS PASS, light and dark (report in
  `docs/restyle_previews/contrast_report.txt`).
- **Verification**: `flutter analyze` clean, 21/21 tests pass. Emulator
  (release APK, 1440x3120 @ 560dpi) S01 light `/tmp/b5c1_s01_light.png` and
  dark `/tmp/b5c1_s01_dark.png`: blue palette applied in both themes; status
  bar icons dark on light / light on dark; navigation bar background and
  icons follow the palette in both themes.
- **Deviation**: none.
### B5 Commit 2 - `refactor(theme): rename legacy color fields and remove preview switch`

- **Files**: `lib/core/theme/app_colors.dart`,
  `lib/core/widgets/collection_card.dart`, `lib/core/widgets/type_badge.dart`,
  `lib/core/widgets/type_thumbnail.dart`,
  `lib/features/collections/presentation/widgets/collection_grid_card.dart`,
  `lib/features/collections/presentation/widgets/collection_stats_strip.dart`,
  `lib/features/library/presentation/widgets/content_preview_card.dart`,
  `docs/BUILD_LOG.md`.
- **Changes**:
  - `thumbnailOliveBg/Fg` -> `thumbnailPrimaryBg/Fg`;
    `thumbnailSandBg/Fg` -> `thumbnailNeutralBg/Fg`.
  - `TypeThumbnail.usesSandTint` -> `usesNeutralTint`; local flags
    `sand` -> `neutral` in the thumbnail/card widgets; comments updated.
  - Preview switch: already removed in commit 1 (no `AppPalette`,
    `APP_PALETTE`, `candidate` ids left).
- **Search result**: `grep -rniE "olive|sand|candidate_?a|b|c|AppPalette|APP_PALETTE"`
  over `lib/` and `test/` Dart files: **0 matches**. Repo-wide (excluding
  `docs/restyle_previews/`, `docs/BUILD_LOG.md`, `web pocket mockups/`,
  `build/`): 0 matches.
- **Verification**: `flutter analyze` clean, 21/21 tests pass,
  `contrast_check.py` exit 0. Emulator S01 light and dark before/after pixel
  diff (crop 0,140..1440,2940): IDENTICAL both themes (pure rename).
- **Deviation**: none.
### B5 Commit 3 - `fix(ui): icon-only sort control on narrow widths for S03 and S04`

- **Files**: `lib/core/widgets/toolbar_sort_button.dart` (new),
  `lib/features/collections/presentation/widgets/collections_section_controls.dart`,
  `lib/features/collections/presentation/widgets/collection_items_toolbar.dart`,
  `lib/core/constants/app_icons.dart` (`sort = Icons.sort`),
  `lib/core/constants/app_strings.dart` (`sortTooltip = 'Sort'`),
  `lib/core/theme/app_spacing.dart` (`compactToolbarWidth = 380`),
  `docs/BUILD_LOG.md`.
- **Changes**:
  - New shared `ToolbarSortButton`: wide layout keeps the current label +
    chevron (capped at `sortControlMaxWidth`); compact layout is a 48dp
    icon-only `IconButton` with tooltip "Sort" and semantics label
    "Sort: <current sort>".
  - S03 and S04 toolbars use `compactSort` when screen width <
    `AppSpacing.compactToolbarWidth` (380dp). At text scale > 1.15 the
    toolbar switches to a `Wrap` so controls move to a second line instead
    of overflowing.
  - Sort button padding set to zero and chevron 16dp so the S04 title
    "Collection Items" fits in full at 411dp (B4 had it truncating).
- **Verification**: `flutter analyze` clean, 21/21 tests pass (overflow matrix
  includes 360x640, 412x915, 411x851 at scale 1.0 and 1.3, light and dark).
  Emulator (release APK):
  - 411dp scale 1.0 light: S03 "My Collections 8 Recently Updated [grid|list]"
    and S04 "Collection Items 12 items Recently Saved [grid|list]" single line,
    full titles. Dark: S03/S04 same layout, palette applied.
  - 360dp scale 1.0 light and dark: S03 "My Collections 8 [sort icon]
    [grid|list]" and S04 "Collection Items 12 items [sort icon] [grid|list]"
    single line, full titles, no truncation.
  - 360dp scale 1.3 light: S03 and S04 wrap the view toggle to a second line,
    no overflow.
- **Deviation**: S04 at 411dp also needed the sort button padding/chevron
  trim to show the full title (B4 log said it fit; the screenshot showed
  "Collection Ite..."). Logged as fixed.
### B5 Commit 4 - `refactor(ui): split subscription screen and tokenize component sizes`

- **Files**: `lib/features/pro/presentation/subscription_screen.dart`,
  `lib/features/pro/presentation/widgets/subscription_hero.dart` (new),
  `lib/features/pro/presentation/widgets/subscription_footer.dart` (new),
  `lib/core/theme/app_spacing.dart` (33 new geometry tokens),
  plus 22 widget/screen files that now read those tokens instead of
  literals (`app_bottom_nav`, `app_bottom_sheet`, `collection_picker_row`,
  `empty_state`, `item_action_menu`, `pro_chip`, `saved_content_tile`,
  `screen_header`, `create_collection_sheet`, `collection_cover_card`,
  `collection_grid_card`, `collection_stats_strip`, `content_preview_card`,
  `plan_option_card`, `search_filter_accordion`, `search_input_field`,
  `settings_tile`, and all `SizedBox` gap literals mapped to existing
  spacing tokens), `docs/BUILD_LOG.md`.
- **Changes**:
  - `subscription_screen.dart` split from 385 to 267 lines: hero + section
    header moved to `SubscriptionHero` / `SubscriptionSectionHeader`, legal
    links moved to `SubscriptionLegalFooter`. No behavior or copy change.
  - New `AppSpacing` tokens (values unchanged): `hairline`, `dividerThickness`,
    `focusBorderWidth`, `selectedBorderWidth`, `dragHandleWidth/Height`
    (40x4), `menuWidth` (224), `iconWellSize` (44), `compactFieldHeight`
    (44), `gridCardHeight` (88), `compactMinButtonWidth/Height` (44x40),
    `emptyStateIconSize` (56), `emptyStateMaxWidth` (260),
    `pickerRowMinHeight` (36), `proChipHeight` (32), `badgeSize` (30),
    `statIconSize` (28), `dotSize` (6), `renewalNoteMaxWidth` (320),
    `heroSubtitleMaxWidth` (300), `heroDotSize` (14), `heroDotOffset` (4),
    `planRadioSize` (20), `planRadioInnerSize` (10), `popularPillOffset`
    (10), `accordionMinHeight` (40), `searchActionSize` (44),
    `searchClearSize` (28), `searchDividerHeight` (16),
    `searchActionRadius` (22), `settingsValueMaxWidth` (110),
    `navInkRadius` (32).
  - Remaining literal geometry outside the theme: only `right: 0` /
    `bottom: 0` (zero offsets) and TextStyle `height:` line-height
    multipliers (1.3, 1.45, 1.5), which are typography, not geometry.
- **File sizes**: `app_strings.dart` 304 lines, `app_typography.dart` 351
  lines. Both are plain token/lookup tables; splitting would be artificial,
  so they stay over 300 (brief allows this). Every other file is under 300
  (`subscription_screen.dart` 267).
- **Verification**: `flutter analyze` clean, 21/21 tests pass. Pixel diff of
  all 10 screens at 411dp, light and dark, release APK, before vs after
  this commit (status bar clock excluded): 9/10 light + 10/10 dark screens
  IDENTICAL. The one light diff was `s07_search`: the "before" capture
  missed the tap and showed Home; the "after" capture shows the real Search
  screen, and its dark before/after pair is IDENTICAL. No pixel change
  from the token move.
### B5 Commit 5 - (skipped) `fix(ui): visual QA fixes`

- Visual QA of all 10 screens at 411dp and 360x640dp, light and dark
  (40 captures in `docs/restyle_previews/final/`) found no new real bug
  that needs a code change. The only real bug found in this batch (S04
  toolbar title truncation at 411dp) was already fixed in commit 3.
- The remaining findings are pre-existing copy-length ellipses and by-design
  scrolling/overlap; they are listed as open items in the QA table below.
  No commit was made for this step.

### B5 Commit 6 - `test: update tests and build log`

- **Files**: `docs/restyle_previews/final/` (new, 40 PNGs: 10 screens x
  light/dark x 411dp/360x640dp), `docs/BUILD_LOG.md`.
- **Tests**: no test file change was needed. The B4 overflow matrix already
  covers all 10 screens at 360x640, 412x915 and 411x851, text scale 1.0 and
  1.3, light and dark. `flutter analyze` clean, 21/21 tests pass.
- **Final QA captures**: `final/411_light`, `final/411_dark`,
  `final/360_light`, `final/360_dark`, 1440x3120 @ 560dpi for 411dp runs and
  720x1280 @ 320dpi for 360dp runs. Every image was inspected.
- **QA findings table** (screen | theme | issue | status):
  - S04 | both | "Collection Items" title truncated to "Collection Ite..." at
    411dp | FIXED in commit 3 (sort button padding/chevron trimmed).
  - S03/S04 | both | title truncated at 360dp after adding sort label |
    FIXED in commit 3 (icon-only sort below 380dp).
  - S03/S04 | both | toolbar overflow at text scale 1.3 | FIXED in commit 3
    (toolbar wraps to a second line).
  - S01/S02 | light/dark | last filter chip is cut at the right edge | open,
    by design: horizontal scroll row, same as mockup.
  - S01/S02/S04/S05 | both | long item/collection titles end with "..." on
    narrow widths | open, by design (single-line ellipsis, full text in S05).
  - S03/S04 | both | grid card descriptions and S04 subtitle "Updated
    recently" ellipsize | open, by design (single-line ellipsis).
  - S06 | both | pasted URL is clipped at "Paste" (no ellipsis) | open,
    pre-existing (single-line editable field, scrolls with cursor).
  - S09 | both | row subtitles "Choose how the applicatio..." and "View and
    manage application stora..." ellipsize at 411dp | open, pre-existing
    (copy is longer than mockup; copy change out of scope).
  - S10 | both | POPULAR pill sits on the yearly card's top border and
    overlaps the title line at 360dp | open, matches mockup offset (-10dp);
    still readable, both themes contrast passes.
  - S10 | light/dark | "Restore Purchases" / benefits / plans / Continue
    spacing and alignments | no issue.
  - S08 sheet over S03 | both | sheet corners, drag handle, 6-icon picker |
    no issue.
  - Status/navigation bars | light/dark | icons and nav bar follow palette in
    all 10 screens | no issue.
  - Contrast | light/dark | all pairs pass (report file) | no issue.
- **Emulator checks (release APK, 1440x3120 @ 560dpi, default palette)**:
  - S06 opened from S04: shows "Reading List / 12 items saved" preselected
    (`/tmp/v_s06_from_s04_bottom.png`).
  - S06 opened from S01: shows empty picker "Select a collection / No
    collection selected" (`/tmp/v_s06_from_s01_bottom.png`).
  - Predictive back S05 -> S02: gesture navigation enabled; slow left-edge
    swipe on S05 shows the Android back preview pill (round left chevron) and
    the screen inset during the drag, release returns to S02 Saved
    (`/tmp/v_back_mid.png`, `/tmp/v_back_after.png`). Logcat:
    `ShellBackPreview onGestureFinished() mTriggerBack == true`,
    `CoreBackPreview onBackNavigationDone backType=4`. The transition is a
    live preview state, not a frame-by-frame animation check.
  - Airplane mode ON: all 10 screens open with no network error (captures in
    temp `airplane_411_light/`). Airplane mode OFF afterwards.
  - Emulator reset: size/density reset (1440x3120 @ 560dpi), night `no`,
    font scale 1.0, airplane mode off, navigation overlay back to the
    original three-button state.
- **Final audit (lib/, excluding `lib/core/theme/` and
  `lib/core/constants/app_icons.dart`)**:
  - literal `EdgeInsets` numbers: 0 (all use AppSpacing tokens; grep hits
    are token names like `x14`)
  - `Radius.circular`: 0; raw `Color(`/`Colors.`: 0; literal `fontSize`: 0
  - raw `Icons.`/`IconData(`: 0 (grep hits are `AppIcons.`)
  - blur: 0; Cupertino: 0
  - geometry literals remaining: `right: 0`, `bottom: 0` (zero offsets) and
    TextStyle `height:` line-height multipliers 1.3 / 1.45 / 1.5
  - files over ~300 lines: `app_strings.dart` 304, `app_typography.dart` 351
    (plain token tables, splitting would be artificial)
- **TODO(logic) count**: 58 in `lib/` (S09 settings 15, S06 save 7 +
  widgets 3, S05 content details 7, item action menu 6, S04 4, S10 3 + footer
  2, S02 3, S03 3, S07 2 + accordion 1, S01 1, S08 1).
---

# LOGIC PHASE — BATCH C1: Architecture, Drift Database, Repositories, READ Paths

Date: 2026-12-19
Branch: `logic/c1-data-layer` (created from `main` at `a1e3f1e merge: B5 palette and polish`; local commits only, never pushed).
Scope: READ paths only (S01-S05). No write feature, no search filtering, no sorting, no settings persistence, no billing, S06-S10 untouched.

## Step 0 — Pre-flight
- `git status` on `ui/b5-palette-polish`: clean except untracked `assets/web-pocket.png` (allowed).
- Merged `ui/b5-palette-polish` into `main` with `--no-ff`, message `merge: B5 palette and polish` (`a1e3f1e`). Branch `logic/c1-data-layer` created from `main`.
- Baseline before coding: `flutter analyze` 0 issues, `flutter test` 21/21 pass.
- Toolchain: Flutter 3.50.1 / Dart 3.14.0, `material_ui` 1.12.0.
- Dependencies added (only the allowed set): `flutter_riverpod` 3.5.0 (pulls `riverpod` 3.5.0), `drift` 2.36.0, `drift_flutter` 0.3.1 (pulls `sqlite3` 3.9.3 with native assets, `sqlite3_flutter_libs` 0.6.0+eol, `path_provider` 2.1.7), `path` 1.9.1, `uuid` 4.7.0; dev: `drift_dev` 2.36.0, `build_runner` 2.17.2. Resolution succeeded with the toolchain and `material_ui`.
- Toolchain check: minimal Drift table + `dart run build_runner build` generated `*.g.dart`, in-memory host test passed, `flutter build apk --debug` passed. No blocker, no fallback needed.
- Host SQLite: Drift tests run on this Windows host. `drift_flutter`/`sqlite3` uses native assets and the test runner bundles `build/native_assets/windows/sqlite3.dll`; in-memory `NativeDatabase.memory()` works in `flutter test` with no platform channels (a `sqlite3` DLL is not taken from the system). Widget tests use `DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true)`.

## Confirmed plan and commit list (actual, in order)
Deviations from the proposed order (explained below):
1. `1510ca7` `chore(deps): add riverpod, drift and build tooling` — `pubspec.yaml`, `pubspec.lock`.
2. `cf83d68` `docs: add architecture notes` — `docs/ARCHITECTURE.md` (113 lines).
3. `dff1593` `feat(db): add Drift schema, DAOs and schema dump` — `lib/data/database/app_database.dart` (+`.g.dart`), `connection.dart`, `tables/{items,collections,tags,item_tags}.dart`, `daos/{item,collection,tag}_dao.dart` (+`.g.dart`), `drift_schemas/drift_schema_v1.json`.
4. `4d74c84` `feat(core): add time label helper` — `lib/core/utils/time_label.dart`, `app_strings.dart` date/time strings, `test/time_label_test.dart`.
5. `7b811c7` `feat(data): add repository interfaces and Drift implementations` — `lib/data/models/*`, `mappers/*`, `repositories/*`, `database/streams.dart`, DAO typed wrappers, `dummy_data_source.dart`, `library_snapshot.dart`.
6. `d2b94c7` `refactor(data): format model dates through the time helper` — 6 widget/screen call sites that still used removed label fields.
7. `d55bad7` `feat(state): add providers and ProviderScope` — `lib/app/providers/{database_provider,repository_providers}.dart`, `lib/features/{home,library,collections}/providers/*.dart`, `lib/core/widgets/async_state_view.dart`, `lib/main.dart`.
8. `61a2ecc` `feat(seed): add debug-only sample data seeder` — `lib/data/seed/{debug_seed,sample_library_data}.dart`, `lib/main.dart`.
9. `efb30f6` `feat(home): read home screen from database` — `lib/features/home/presentation/home_screen.dart`, `test/widget_test.dart` (in-memory seeded harness).
10. `e06737f` `feat(library): read saved screen from database` — `lib/features/library/presentation/saved_screen.dart`.
11. `e006d18` `feat(collections): read collections, details and content details from database` — `collections_screen.dart`, `collection_details_screen.dart`, `content_details_screen.dart`, `collection_grid_card.dart`.
12. `a8601d3` `feat(ui): add first-run empty states for home, saved and collections` — `home_screen.dart`, `saved_screen.dart`, `collections_screen.dart`, `collection_stats_strip.dart` (zero-state counts).
13. `fb86498` `test: add repository, provider and screen tests` — `test/database_test.dart`, `test/mappers_test.dart`, `test/widget_test.dart`.
14. `bb4d557` `test: cover neutral error view` — `test/widget_test.dart` (one rendering test for `AppErrorView`).

### Deviations and why
- **Time helper before repositories (commit 4 instead of 5):** `SavedItem` and `Collection` now store `DateTime createdAt/updatedAt` (the temporary `savedAtLabel`/`updatedAtLabel` fields are removed), so widgets need the formatter before the repository commit; `d2b94c7` converts the call sites that still used label fields.
- **Commit 5 split into `7b811c7` + `d2b94c7`:** the model field removal affects widget call sites outside `lib/data`; `7b811c7` alone does not compile until `d2b94c7` is applied. Both are local commits and were verified together (analyze + tests + emulator) before continuing.
- **Seed before screen conversions:** widget tests seed an in-memory DB with the same `seedSampleData()` function, so the seeder was needed before S01-S03 could be tested against populated data.
- **Extra commit `bb4d557`:** render test for the invented neutral error view, added during final QA.
- The rest of the commit list matches the requested order and messages.

## Schema (schemaVersion 1)
- `items`: `id TEXT PK`, `type TEXT NOT NULL`, `title TEXT NOT NULL`, `url TEXT NULL`, `source TEXT NULL`, `description TEXT NULL`, `collection_id TEXT NULL REFERENCES collections(id) ON DELETE SET NULL`, `is_favorite INTEGER NOT NULL DEFAULT 0`, `created_at INTEGER NOT NULL` (UTC epoch ms), `updated_at INTEGER NOT NULL` (UTC epoch ms), `thumbnail_key TEXT NULL`.
- `collections`: `id TEXT PK`, `name TEXT NOT NULL`, `icon_key TEXT NOT NULL`, `color_hex TEXT NULL`, `description TEXT NULL`, `created_at INTEGER NOT NULL`, `updated_at INTEGER NOT NULL`.
- `tags`: `id TEXT PK`, `name TEXT NOT NULL UNIQUE COLLATE NOCASE`, `created_at INTEGER NOT NULL`.
- `item_tags`: `item_id TEXT NOT NULL REFERENCES items(id) ON DELETE CASCADE`, `tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE CASCADE`, composite PK (`item_id`, `tag_id`).
- Indexes: `items(collection_id)`, `items(created_at)`, `items(type)`, `items(is_favorite)`, `item_tags(tag_id)`.
- Foreign keys: `connection.dart` sets `PRAGMA foreign_keys = ON` in `DriftNativeOptions(setup: ...)`; `AppDatabase.migration.beforeOpen` also runs `customStatement('PRAGMA foreign_keys = ON')` for other open paths. Proven by `test/database_test.dart` (delete collection -> items unfiled, delete item -> item_tags cascade).
- Counts: collection item counts, preview types, per-type counts and library totals are always computed with SQL `COUNT`/`GROUP BY`; nothing is stored.
- Migration strategy: skeleton in `AppDatabase` (`onCreate` createAll + seed handled outside; `onUpgrade` stub with comment for future migration steps). Schema dump: `drift_schemas/drift_schema_v1.json` (drift_dev schema dump) for future schema tests.
- IDs: uuid v4 strings (`uuid` 4.7.0), generated in Dart (no DB default).

## N+1 avoidance
- Items (all / recent / by collection / by id): `items LEFT JOIN collections` (one query) + one batched `item_tags JOIN tags` query for the visible item ids; combined in Dart via `combineLatest2` in `lib/data/database/streams.dart`. `watchById` uses two filtered queries (item+collection, tags for that id). No per-row queries.
- Collections: one collections query + one batched `(collection_id, type)` `GROUP BY` query for preview types; item counts via `LEFT JOIN items ... GROUP BY`; totals via SQL `COUNT`.
- Item rows carry `collectionName` and `tags` in the read model (`SavedItem`), so tiles/cards do not query again.

## Models, repositories and providers
- Models stay in `lib/data/models` (no `lib/domain`; documented in `docs/ARCHITECTURE.md`).
- `SavedItem`: `id, type, title, url, source, description, collectionId, collectionName, isFavorite, createdAt, updatedAt, thumbnailKey, tags`; `tagIds` getter derived from `tags`. `Collection`: `id, name, iconKey, colorHex, description, createdAt, updatedAt`. Added `CollectionSummary` (collection, itemCount, previewTypes) and `LibraryTotals` (totalItems, totalCollections). `Tag` unchanged.
- Repositories (pure Dart interfaces, no Flutter imports): `ItemRepository` (`watchRecent({limit})`, `watchAll()`, `watchByCollection(id)`, `watchById(id)`, `watchCountByType()`), `CollectionRepository` (`watchAll()`, `watchById(id)`, `watchTotals()`), `TagRepository` (`watchAll()`, `watchForItem(itemId)`); Drift implementations in `drift_*_repository.dart` using DAO streams.
- Ordering: `watchAll`/`watchByCollection` order by `createdAt DESC, id ASC`; `watchRecent` adds `LIMIT`.
- Riverpod: `databaseProvider` (single `AppDatabase`, closed via `ref.onDispose`), `repositoryProvider`s, per-feature providers: `recentItemsProvider`, `homeCollectionsProvider`, `allItemsProvider`, `itemByIdProvider(id)`, `itemCountsByTypeProvider`, `allTagsProvider`, `collectionsProvider`, `libraryTotalsProvider`, `collectionByIdProvider(id)`, `collectionItemsProvider(id)`. App wrapped in `ProviderScope` in `main.dart`. No codegen for Riverpod, no freezed, no json_serializable.

## Screens converted (READ paths)
- S01 Home: `recentItemsProvider(limit: 3)` + `homeCollectionsProvider(limit: 4)`; chips/sort/view toggle stay visual-only.
- S02 Saved: `allItemsProvider` (30 items), `itemCountsByTypeProvider`; search/sort/filter chips remain visual-only TODO(logic).
- S03 Collections: `collectionsProvider` + `libraryTotalsProvider` (folders/items strip).
- S04 Collection Details: `collectionByIdProvider(id)` + `collectionItemsProvider(id)`; unknown id -> existing not-found state; empty collection -> existing empty state.
- S05 Content Details: `itemByIdProvider(id)` + `allTagsProvider`; unknown id -> existing not-found state. Favorite/tag edit/menu actions remain visual-only TODO(logic).
- Still on dummy data (untouched): S06 Save Content (uses `LibraryLoader`/`LibrarySnapshot` from `assets/dummy/*.json`), S07 Search (`dummy_search.dart` + `LibraryLoader`), S08 Create Collection sheet (static UI), S09 Settings (`settings_snapshot.dart`), S10 Subscription (`dummy_pricing.dart`).
- Dummy files kept: `dummy_data_source.dart` (now also maps old label strings to `DateTime` models for S06/S07), `library_loader.dart`, `library_snapshot.dart`, `dummy_search.dart`, `dummy_pricing.dart`, `settings_snapshot.dart`. `assets/dummy/{items,collections,tags}.json` kept.

## Invented copy and first-run empty states (NOT in mockups)
All copy lives in `lib/core/constants/app_strings.dart`:
- Loading: existing minimal spinner via `AppLoadingView` (same as B5).
- Error (INVENTED): `loadError = 'Could not load your library.'` shown by `AppErrorView` in `lib/core/widgets/async_state_view.dart`. Neutral text, no retry button (no write/refresh logic in C1). Verified by widget test `neutral error view renders the invented error message`; no device screenshot (not triggerable in a healthy build).
- S01 Home, recent section empty (INVENTED): title `No saved content yet`, body `Save links, posts, videos, notes and more. They will show up here.`; no action button (S01 has no existing save-entry navigation wired to logic).
- S01 Home, collections section empty (INVENTED): title `No collections yet`, body `Create collections to keep related saves together.`; no action button on S01.
- S02 Saved, whole list empty (INVENTED): title `Nothing saved yet`, body `Content you save will appear here, ready to organize.`; shown inside the existing list area; no CTA.
- S03 Collections, whole grid empty (INVENTED): title `No collections yet`, body `Create a collection to organize your saved content.`; includes one `Create Collection` action that reuses the existing S08 `CreateCollectionSheet` navigation already present on S03 (no new logic).
- S04 already had its designed empty state; unchanged. S05 not-found unchanged.
- Screenshots: `docs/c1_previews/empty_light/{s01_home,s02_saved,s03_collections}.png`, `docs/c1_previews/empty_dark/{s01_home,s02_saved,s03_collections}.png` (411dp, release build without flag, fresh install). Light and dark reviewed.

## Debug seed and JSON assets finding
- Sample data moved to `lib/data/seed/sample_library_data.dart` (raw JSON strings, 69 lines) + `lib/data/seed/debug_seed.dart`: `seedDebugDataIfEnabled()` runs `seedSampleDataIfEmpty()` only when `kDebugMode || kProfileMode` (guard is compile-time: `kReleaseMode || !const bool.fromEnvironment('SEED_SAMPLE_DATA')` returns immediately). `SEED_SAMPLE_DATA=true` is supplied with `--dart-define`.
- Idempotent: checks `items` count == 0 in a transaction; a second launch inserts nothing (`30 items, 8 collections, 10 tags, 48 item_tags` after relaunch).
- Seed timestamps: `createdAt = now - ageMinutes`, `updatedAt = now - ageMinutes + offset`; offsets chosen so B5 relative labels ("2 hours ago", "Yesterday", "2 days ago" ...) match. `WatchAll` orders by `createdAt DESC`, so a few rows reorder compared to B5 JSON order (see pixel diff).
- `assets/dummy/*.json` still ship in the release APK because S06/S07 still use them: raw size 16,062 bytes (`items.json` 14,024 + `collections.json` 1,551 + `tags.json` 487 + `.gitkeep` 0), well under the ~100 KB threshold, so they stay for now (no question needed). They should be removed when S06/S07 are converted (C2/C3).
- Release seed reachability: release build with no flag starts empty (verified on emulator, light + dark). The seed sample string `Minimal Workspace Inspiration` appears 0 times in `lib/arm64-v8a/libapp.so` of the release APK (tree-shaken since the guard is const), so the seed data is not even bundled in release code.

## Verification
- Analyze: `flutter analyze` -> No issues found.
- Tests: `flutter test` -> 55/55 pass on Windows host (13 database, 10 time_label, 5 mappers, 27 widget).
- Emulator: `emulator-5554`, Android phone 1440x3120@560dpi (original), captures at 1080x2400@420 (411dp).
- Check 1 — Fresh install (release APK, no flag; installed after uninstall): S01 shows both new empty states, S02 "Nothing saved yet", S03 "No collections yet" with Create Collection; captured light and dark. Screenshots reviewed.
- Check 2 — Seeded debug build (`--dart-define=SEED_SAMPLE_DATA=true`): S01-S05 populated, captured light and dark at 411dp (`docs/c1_previews/seeded_411_{light,dark}/`, all 10 screens). Pixel diff against `docs/restyle_previews/final/411_{light,dark}/` with Pillow (channel delta > 8 counts as changed); report at `docs/c1_previews/pixel_diff_report.txt`:
  - S01 Home: light 0.057%, dark 0.037% — bbox only status-bar clock area (y 39-71); content pixel-identical.
  - S03 Collections: light 0.057%, dark 0.037% — status-bar clock only; content pixel-identical (8 Folders / 30 Items / collection item counts and preview types identical).
  - S04 Collection Details: light 0.044%, dark 0.037% — status-bar clock only; content pixel-identical.
  - S02 Saved: light 2.218%, dark 4.189% — row order differs below row 3 (newest-first by `createdAt`; seeded items with equal labels now interleave: "How to Build Better Reading H..." and "Useful Productivity Techniques" appear before older items; B5 used JSON array order). Visual design and labels unchanged; remaining pixels are the clock.
  - S05 Content Details (same item "Useful Design Resources"): light 0.176%, dark 0.156% — only date strings differ because dates are now real relative to today (`December 17, 2026` / real Saved Date, Last Updated vs mock `November 28, 2026`); layout, icons, colors unchanged. Clock also contributes.
- Check 3 — Force-stop and relaunch: after `am force-stop` + relaunch, DB pulled from `app_flutter/web_pocket.sqlite` has `items 30, collections 8, tags 10, item_tags 48`; S03 shows 8 Folders / 30 Items; no duplicate rows. Seed idempotency also unit-tested (`seedSampleDataIfEmpty` true then false, counts unchanged).
- Check 4 — Airplane mode ON (`airplane_mode_on=1`): all 10 screens open with data and no error view; S06/S07/S08/S09/S10 still dummy and working; `adb logcat -s flutter:E` -> 0 bytes after the full pass. Contact sheet: `docs/c1_previews/airplane_contact_sheet.png`.
- Check 5 — Release build (`flutter build apk --release`, no flag): installs and starts empty (same as check 1); seed path unreachable by compile-time const guard; seed sample string absent from release `libapp.so`.
- Emulator reset: `wm size reset` (1440x3120), `wm density reset` (560), airplane mode off, `cmd uimode night no`, `font_scale 1.0`, three-button nav unchanged; debug build uninstalled, fresh release APK installed.
- Debug seeded dark-mode checks are captured in `seeded_411_dark`; light/dark visual checks done for empty and seeded states.

## Release APK size before/after
- B5 release APK: 48,894,999 bytes (46.6 MB).
- C1 release APK (no flag): 56,991,767 bytes (54.4 MB). Delta +8,096,768 bytes (+7.7 MB), mostly `libsqlite3.so` (~1.7 MB per ABI) and Drift/Riverpod Dart code.
- `assets/dummy/*.json` still in APK: ~16 KB raw (see above).
- Debug APK with seed flag: built to `build/app/outputs/flutter-apk/app-debug.apk` for the emulator checks only; not a release artifact.

## Tests added
- `test/time_label_test.dart` (10): just now, minutes, hours, Yesterday, days, weeks, older, date and date-time formatting across boundaries.
- `test/database_test.dart` (13): schema creates; FK enforcement; collection delete -> `collectionId` null; item delete -> `item_tags` cascade; tag name unique case-insensitive; derived counts for empty DB, collection with 0 items, unfiled items; `watchRecent` ordering and limit; `watchByCollection`; repository totals; seed idempotency.
- `test/mappers_test.dart` (5): item type parsing, item row mapping with collection name/tags, collection mapper, tag mapper, date/UTC mapping.
- `test/widget_test.dart` (27): existing overflow matrix (all 10 screens, small size), empty vs populated S01/S02/S03, S04 empty vs populated, S04/S05 not-found, error view rendering; uses `ProviderScope` overrides with `NativeDatabase.memory()` and `seedSampleData()`, no platform channels.
- Note: `test/widget_test.dart` is longer than 300 lines (test harness, pre-existing growth); new `lib/` files are under 300 lines, `app_strings.dart` is 326 lines (pre-existing plus C1 copy).

## TODO(logic) markers
- Count unchanged: 58 in `lib/` before C1 and 58 after; only read paths were converted, no write/search/sort/settings marker was removed.
- Per file (grouped in final report by screen/batch): item_action_menu 6, content_details_screen 7, collection_details_screen 4, collections_screen 3, saved_screen 3, home_screen 1, create_collection_sheet 1, save_content_screen 7, save_content_type_section 1, save_link_card 1, save_options_card 1, search_screen 2, search_filter_accordion 1, settings_screen 15, subscription_screen 3, subscription_footer 2.

## Screenshots committed with this log
- `docs/c1_previews/empty_light/*.png`, `docs/c1_previews/empty_dark/*.png` (6): first-run empty states, release APK no flag.
- `docs/c1_previews/seeded_411_light/*.png`, `docs/c1_previews/seeded_411_dark/*.png` (20): seeded debug build, all 10 screens at 411dp.
- `docs/c1_previews/airplane_contact_sheet.png`: 10-screen pass in airplane mode.
- `docs/c1_previews/pixel_diff_report.txt`: raw pixel-diff output (changed pixels > 8, bbox) for S01-S05 light and dark.
# Batch C2 - Write paths (save, edit, delete, favorite, move, tags, collections, Open Original)

Branch: `logic/c2-write-paths` (local only, never pushed), base `43081f9 merge: C1 data layer and read paths`.
Stack unchanged: Drift + flutter_riverpod 3.x plain `Notifier`/`Provider` (no codegen, no freezed), `AppNavigator` push routing. Only new dependency: `url_launcher`. Share stays a TODO(C5) stub. C3 (search/sort/filter/settings) not started.

## Commits in this batch

| Hash | Message | Main files | Decisions / deviations |
| --- | --- | --- | --- |
| `e4d6d3f` | refactor(strings): split app_strings.dart by feature (zero visual change) | `lib/core/constants/app_strings.dart` (barrel) + `strings/*.dart` (13 files), 35 files with import-only changes | Committed BEFORE the deps commit (plan order swapped so all later UI files import the split strings). No string text changed. |
| `3e77b79` | chore(deps): add url_launcher and android queries | `pubspec.yaml`, `pubspec.lock`, `AndroidManifest.xml` | `url_launcher ^6.3.3`; `<queries>` VIEW intents for https and http (Android 11+ package visibility). |
| `18e1179` | feat(domain): add validators, url normalization, type detection, exceptions | `lib/data/domain/*.dart`, `lib/data/models/new_item.dart`, `lib/data/policy/limit_policy.dart` | Pure Dart. `NewItem`/`ItemUpdate` inputs; `LimitPolicy` interface + `AlwaysAllowLimitPolicy`. |
| `bdd0b8e` | feat(db): schema tweaks (unique collection name, normalizedUrl) and dump | tables, DAOs (+`.g`), `drift_schemas/drift_schema_v1.json`, `debug_seed.dart` | Schema v1 edited in place (no version bump). DAO write helpers added. Seed fills `normalizedUrl`. |
| `c6f79eb` | feat(data): add write APIs, limit policy hook and clock provider | repo interfaces + Drift implementations, `clock.dart`, `clock_provider.dart`, `repository_providers.dart`, `test/database_test.dart` | Writes validate, use injected Clock/UUID, run in one transaction. |
| `2356e7f` | feat(state): add write controllers with submitting state | `save_item_controller.dart`, `item_actions_controller.dart`, `collection_actions_controller.dart`, `error_message.dart`, `validation_strings.dart`, C2 strings | `Notifier<AsyncValue<void>>`, `state.isLoading` blocks a second call. |
| `e171937` | chore(build): disable Kotlin incremental compilation | `android/gradle.properties` | Workaround for "Could not close incremental caches" when compiling `url_launcher_android`. Deviation: not in the original commit plan; needed for local builds. |
| `e9979a4` | feat(ui): add shared C2 widgets, open original helper and strings | `app_feedback.dart`, `confirm_dialog.dart`, `tag_editor_sheet.dart`, `collection_picker_sheet.dart`, `open_url.dart`, `app_navigator.dart`, controllers (format only) | All SnackBars through `AppFeedback`. Navigator `showCreateCollectionSheet(context, {collection})` and `openEditItem(...)`. |
| `30979be` | feat(save): wire S06 create and edit form to SaveItemController | `save_content_screen.dart`, `save_form.dart`, `save_form_actions.dart` (part), `content_type_picker_sheet.dart`, save widgets | S06 create mode starts empty. Edit mode reuses S06 (`itemId`), hides type selector. |
| `bcd07f1` | feat(collections): wire create/edit/delete collection and options sheet | `create_collection_sheet.dart`, `collection_options_sheet.dart`, `collections_screen.dart`, `collection_details_screen.dart` | S08 sheet used for create + edit; delete confirms and keeps items unfiled. |
| `2d52636` | feat(library): wire item actions, S05 details, S03/S04 wiring and empty CTAs | `item_action_menu.dart`, `content_details_screen.dart`, `saved_screen.dart`, `home_screen.dart` | Action menu static `show(...)` returns action then runs via `ItemActionsController`. S01 empty states now have CTAs. |
| `d743a01` | fix(ui): make invented sheets scrollable and ignore second submit result | tag editor, collection picker, content type picker, create collection sheet, `save_form_actions.dart` | Found by widget tests: 65% height cap overflowed at 600px height; double tap on Save popped twice because the second `null` result was not ignored. |
| `6513b37` | test(write): add domain, repository, controller and widget tests for C2 | `test/domain_test.dart`, `test/write_repository_test.dart`, `test/controllers_test.dart`, `test/write_widget_test.dart`, `test/widget_test.dart` (1 updated test) | 75 new tests; all 130 tests pass. |
| `398e927` | docs(c2): update architecture and record C2 write paths in build log | `docs/BUILD_LOG.md`, `docs/ARCHITECTURE.md`, `docs/c2_previews/**` | Screenshots from the debug and release APK runs. |

Deviations from the plan:
- Commit order: strings refactor (`e4d6d3f`) landed before the deps commit (`3e77b79`).
- Planned commits 7-11 were grouped into five feature commits (`e9979a4`, `30979be`, `bcd07f1`, `2d52636`); the empty-state CTAs for S01 travelled with `2d52636`.
- Two extra fix/chore commits were needed (`e171937` build workaround, `d743a01` overflow + double-pop fix found by tests).
- `assets/web-pocket.png` is an untracked leftover from earlier batches and is NOT part of C2.
- File length: `content_details_screen.dart` 323, `drift_item_repository.dart` 327, `item_action_menu.dart` 342, `create_collection_sheet.dart` 349 lines (slightly over the ~300 guideline; layout/test coverage kept in the same files).

## Schema v1 edits (in place, no version bump)

- `collections.name`: `NOT NULL COLLATE NOCASE` + unique index `idx_collections_name_unique`.
- `items.normalized_url`: nullable TEXT + index `idx_items_normalized_url`; filled by repository writes and by the debug seed.
- `drift_schemas/drift_schema_v1.json` regenerated; `app_database.g.dart` rebuilt with build_runner.
- Comment added in `app_database.dart`: schema version 1 because the app has not had its first public release; from the first public release every schema change needs a version bump, a migration and a migration test.

## Validation and normalization (domain layer)

All writes are validated inside the repository call before any insert/update.

| Field | Rule | Error (`field`,`reason`) |
| --- | --- | --- |
| Item URL | trimmed; required for link types (website, social, video, image, article); optional for note/custom | url: required / invalid / unsupportedScheme / emptyHost |
| URL scheme | only http and https with non-empty host | unsupportedScheme / emptyHost / invalid |
| Item title | trimmed; 1-200 chars; link types may be empty and then derive the host (without `www.`) | title: required / tooLong |
| Description | optional; trimmed; max 2000 chars | description: tooLong |
| Collection name | trimmed; 1-40 chars; unique case-insensitively | name: required / tooLong; duplicate -> `DuplicateException(existingId)` |
| Collection description | same as description (max 2000) | description: tooLong |
| Tags | trimmed, inner whitespace collapsed; 1-30 chars; case-insensitive unique within a list (first spelling kept; existing tag reused case-insensitively) | tag: required / tooLong |

Other rules:
- `normalizeUrl`: lowercase scheme and host; strip fragment; strip default ports 80/443; keep non-default ports; remove tracking params `utm_*`, `fbclid`, `gclid`; keep other query params in order; remove trailing `/` on a bare path only. Original URL is stored, displayed and opened.
- Type detection (preselection only, no network): video hosts -> video; social hosts -> social; image file extensions -> image; otherwise website. The user can change the type before saving.
- Title derived from host is persisted as the title (marked `derived` only in `ResolvedTitle`, not persisted as a flag).
- Time: `clockProvider` (UTC). Writes set `updatedAt` from the clock; `createdAt` never changes; moving/adding/removing items also touches affected collections' `updatedAt`.
- IDs: UUID v4 (`package:uuid`).
- Duplicate URL warning: S06 calls `findDuplicate` (normalized URL) before create; if an existing item matches (and is not the item being edited), `ConfirmDialog` "Already saved" / "You already saved this. Save anyway?" lets the user cancel or save anyway (duplicates are allowed, not blocked).
- `LimitPolicy` is checked before item and collection inserts; `LimitReachedException` if denied, with no row written. Default policy always allows. No numbers/prices added; S10 untouched.
- Transactions: item + tags + tag links + collection touch (create/update), delete + collection touch, move + two collection touches, tags replace + item touch all run in one Drift transaction. A failure rolls everything back.
- Double submit: controllers ignore a second call while `state.isLoading` and return `null`; forms disable primary buttons while submitting and ignore a `null` result (so the second tap never pops a second route). Verified by unit and widget tests and on the emulator with two rapid taps.
- Open Original: `openOriginalUrl` checks url non-null, normalizes/validates, calls `launchUrl(..., LaunchMode.externalApplication)`. Missing/invalid/launch failure -> one SnackBar, never throws. Share is still TODO(C5).

## Invented UI (not in mockups; built minimally from existing tokens/widgets)

Logged as INVENTED in code comments:
- `ConfirmDialog` (destructive confirm uses `c.error` bg / `c.surface` fg) - item delete, collection delete, discard changes, duplicate-save warning.
- `AppFeedback` (`lib/core/widgets/app_feedback.dart`) - the only SnackBar path (`show`, `showOn`).
- `TagEditorSheet` - current tags as removable chips, text field + Add, existing tags as suggestions, Done; inline validation.
- `CollectionPickerSheet` - "No collection", collections with counts, "Create Collection" row returning createNew; row highlights the selected collection.
- `ContentTypePickerSheet` - Website, Social Post, Video, Image, Article, Other (custom); preselected from URL detection; hidden in edit mode.
- S06 edit mode - reuses S06 with prefilled fields, title "Edit details", button "Save Changes", no type selector/segmented control.
- Inline field errors under URL, title, description and collection name.
- Content type badge text for the detected type.
- S01 empty recent/collections CTAs (Save New Content, Create Collection) and the earlier C1 empty states.
- `CollectionOptionsSheet` (Edit / Delete) used from S03 card overflow and S04 cover overflow.
- Copy added to `shared_strings.dart`, `save_strings.dart`, `item_action_strings.dart`, `collections_strings.dart`, and new `validation_strings.dart`. No literal user-facing strings in widgets.

## TODO(logic) audit (accurate; C1 log counts were not exact)

C1 log listed "58 markers" with per-file counts; the per-file counts did not match the code. Actual count at base `43081f9`: **58** occurrences of `TODO(logic)` in `lib/` (including 3 doc-comment sentences). After C2: **34** occurrences (24 removed, 0 added). 3 of the 34 are doc-comment mentions inside `subscription_screen.dart`, `search_filter_accordion.dart` and `settings_screen.dart`.

| File | C1 | C2 | Removed in C2 (wired) | Remaining in C2 (what / batch) |
| --- | --- | --- | --- | --- |
| `lib/core/widgets/item_action_menu.dart` | 6 | 1 | Open content, Edit flow, Remove from collection, Toggle favorite, Delete after confirm | Share sheet (C5) |
| `lib/features/library/presentation/content_details_screen.dart` | 7 | 1 | Collection picker, tag editor, delete item, open URL, toggle favorite, doc sentence | Share item (C5) |
| `lib/features/save/presentation/save_content_screen.dart` | 7 | 0 | Paste (2), content type picker, collection picker, tag picker, validate+save, doc sentence | - (file rewritten; markers gone) |
| `lib/features/save/presentation/widgets/save_content_type_section.dart` | 1 | 0 | Doc sentence (picker wired) | - |
| `lib/features/save/presentation/widgets/save_link_card.dart` | 1 | 0 | Comment about empty callbacks | - |
| `lib/features/save/presentation/widgets/save_options_card.dart` | 1 | 0 | Doc sentence (tag editor wired) | - |
| `lib/features/collections/presentation/create_collection_sheet.dart` | 1 | 0 | Validate and save new collection | - |
| `lib/features/collections/presentation/collection_details_screen.dart` | 4 | 3 | Collection options menu | Share collection (C5); filters and sort (C3) |
| `lib/features/collections/presentation/collections_screen.dart` | 3 | 2 | - | Collection filters and sort (C3) |
| `lib/features/home/presentation/home_screen.dart` | 1 | 1 | - | Search filters sheet (C3) |
| `lib/features/library/presentation/saved_screen.dart` | 3 | 3 | - | Search filters sheet, sort menu, grid layout (C3) |
| `lib/features/search/presentation/search_screen.dart` | 2 | 2 | - | Clear filters, apply filters (C3) |
| `lib/features/search/presentation/widgets/search_filter_accordion.dart` | 1 | 1 | - | Doc sentence about filter stubs (C3) |
| `lib/features/settings/presentation/settings_screen.dart` | 15 | 15 | - | Doc sentence + 14 row actions: theme, appearance, backup/restore, import, export, storage, clear cache, privacy, permissions, local data, help, feedback, rating, about (C4/C5) |
| `lib/features/pro/presentation/subscription_screen.dart` | 3 | 3 | - | Doc sentence + restore purchases, billing flow (not in C2; S10 untouched) |
| `lib/features/pro/presentation/widgets/subscription_footer.dart` | 2 | 2 | - | Terms of Service, Privacy Policy links (not in C2) |
| **Total** | **58** | **34** | **24** | |

No C2 marker remains in save, item action, content details or collection write paths. Dummy data still used only by S07 Search, S09 Settings and S10 Subscription; S06 no longer imports `LibraryLoader`/`LibrarySnapshot`/dummy JSON.

## Tests added (commit `6513b37`)

- `test/domain_test.dart` (24): URL normalization (case, ports, fragments, tracking params, trailing slash, bad schemes), `validateUrl`, title rules and host derivation, description/collection/tag rules, tag dedupe, type detection.
- `test/write_repository_test.dart` (20): create link/note with tags and collection, derived title, validation failures write nothing, unknown collection, duplicate normalized lookup, update keeps `createdAt` / bumps `updatedAt` / replaces tags / moves, setFavorite/move/setTags/delete, streams emit after write, transaction rollback on injected failure (create and update, via throwing `Uuid`), `LimitPolicy` denial for item and collection, collection create/update duplicate + trim, delete collection keeps items unfiled and keeps tags, idempotent tag create, clock-driven timestamps.
- `test/controllers_test.dart` (6): double submit returns null and writes one row (item and collection), live streams, duplicate pre-check, validation error state, duplicate collection error, delete collection keeps items, item actions (favorite, move, tags, remove, delete).
- `test/write_widget_test.dart` (25): S06 happy path live updates on S01/S02/S03, note unfiled + validation, invalid URL error, duplicate URL warning (Cancel / Save Anyway), discard guard, double tap Save = one row, edit mode from S05 via menu, S05 favorite toggle, S05 delete confirm pops and removes, S05 tag editor (validation + add), collection picker unfiled, action menu per item state, S08 create + duplicate name inline, double tap Create = one row, S03 delete collection keeps items, collection edit sheet, invented sheets/dialogs overflow matrix at 360x640 / 412x915 / 411x851, scale 1.0/1.3, light/dark, edit mode hides type selector, tag suggestions, picker rows, empty collections CTA, S06 at 360x640 scale 1.3, description too long error, edit clears tags, updatedAt changes but createdAt does not.
- `test/widget_test.dart`: one existing test updated (`S06 opens from S01 and S04 with the collection preselected` now leaves the empty create form with the Back button instead of the old prefilled Save).
- Totals: `flutter analyze` 0 issues; `flutter test` 130 passed (55 previous + 75 new).

## Emulator verification (fresh debug install, no seed flag)

Device: `emulator-5554`, capture size 1080x2400 density 420 (411dp), font scale 1.0, light mode, airplane off, three-button navigation. Debug APK built with no `--dart-define`; fresh uninstall + install; DB checked via `run-as` pull (SQLite) after each check.

| # | Check | Result |
| --- | --- | --- |
| 1 | Create collection | PASS - S03 empty state -> S08 -> name "Reading List" -> sheet closes, SnackBar "Collection created", S03 shows "Reading List, 0 items", DB `collections` has the row. Screens: `02`, `03`. |
| 2 | Save link with tags into it | PASS - S04 empty -> Add Content -> S06 preselected Reading List -> URL `https://example.com/c2-guide`, title "C2 Guide", tag `design` via tag editor -> Save to Library pops to S04 showing "1 saved item" and the row; DB row has collection id, normalized URL, tag link `design`. Screens: `04`-`11`. |
| 3 | Save note unfiled | PASS - S01 Save New Content -> Note -> title "Unfiled note" -> Save pops to S01; "Unfiled note" appears live in Recently Saved; S02 shows 2 items; DB note has `url NULL`, `collection_id NULL`. Screens: `12`-`14`. |
| 4 | Favorite / edit / move / remove / delete item | PASS - toggle favorite (DB 1); menu -> Edit Details -> append " Edited" -> Save Changes -> S05 shows "C2 Guide Edited", collection and favorite kept; collection row -> picker -> Create Collection "Work" -> item moves to Work; menu -> Remove from Collection -> "Unfiled"; quick Delete -> confirm -> S05 pops to S02, row gone. Screens: `15`-`23`, `29`-`31`. |
| 5 | Duplicate URL with utm warning | PASS - Save New Content with `https://example.com/c2-guide?utm_source=test` -> Save -> "Already saved" dialog; Cancel returns to filled form; Discard guard shown on Back and discards; item count unchanged (2). Screens: `24`, `25`. |
| 6 | Delete collection keeps items unfiled | PASS - item moved back into Reading List; S04 Collection options -> Delete Collection -> confirm "Delete collection?" -> Delete; S03 shows only Work; DB collections = [Work], items still 2 and the link item has `collection_id NULL`. Screens: `26`-`28`. |
| 7 | Force-stop / relaunch persists | PASS - force-stop + start; S01/S02 still show "Unfiled note", S03 shows "Work"; DB items 1 (note) and collection Work survived. Screens: `32`-`34`. |
| 8 | Open Original opens browser; airplane mode no crash | PASS - Open Original opened Chrome (`com.android.chrome/...FirstRunActivity` via VIEW intent); back returned to S05. Airplane mode ON, Open Original again opened Chrome, logcat had no `FATAL EXCEPTION` / AndroidRuntime crash for the app; airplane mode disabled afterwards. Screens: `37`-`39`. |
| 9 | Rapid double-tap Save / Create = one row | PASS - two taps ~100ms apart on "Save to Library" created exactly one item titled `example.com` (derived from host) and popped once to Home; two taps on "Create Collection" created exactly one "Double" collection (DB collections = Double, Work). Screens: `35`, `36`. |
| 10 | Keyboard at 360x640, scale 1.3 on S06 and tag editor | PASS - `wm size 945x1680`, density 420, font_scale 1.3: URL field, description/title field and tag editor field + Add + Done all stay above the IME; sheet is scrollable; no overflow. Screens: `docs/c2_previews/keyboard_360_light/01`-`05`. |
| 11 | Predictive/system back S05 -> S02 | PASS - opened item from S02, keyevent BACK returned to S02 with S05 gone and Saved tab selected. Screen: `docs/c2_previews/dark/10_s02_after_back_dark.png`. |
| 12 | Dark mode invented components | PASS - dark pass at 411dp: S01/S02/S05, S06 create, content type picker (picked Social Post, badge updated), tag editor, discard guard, collection picker. Screens: `docs/c2_previews/dark/02`-`10` (dark `01` discard shot was not produced; `06_discard_guard_dark.png` is the discard guard). |
| 13 | Release APK fresh install (no flag) | PASS - uninstalled debug, installed release APK, app opens on Home with empty states ("No saved content yet"), no seed data. Screen: `40_release_fresh_install.png`. |

Emulator reset after checks: `wm size reset` (1440x3120), `wm density reset` (560), `font_scale 1.0`, `cmd uimode night no`, airplane mode off, three-button navigation untouched; debug build uninstalled and fresh release APK installed.

## Release APK size before/after

- C1 release APK (no flag): 56,991,767 bytes (54.4 MB).
- C2 release APK (no flag): 58,045,105 bytes (55.4 MB). Delta +1,053,338 bytes (+1.0 MB), mainly the `url_launcher` plugin. Debug APK 212,638,030 bytes (debug only, not a release artifact).
- `assets/dummy/*.json` still in the APK (used by S07/S09/S10); ~16 KB raw.

## Screenshots committed with this log

- `docs/c2_previews/light/` (40): full light walkthrough of checks 1-9 including invented menu, pickers, sheets, dialogs, SnackBar-visible states, edit mode, duplicate warning, discard guard, collection options, delete confirms, relaunch and release fresh install.
- `docs/c2_previews/keyboard_360_light/` (5): S06 and tag editor at 360x640 scale 1.3 with and without keyboard.
- `docs/c2_previews/dark/` (9): dark mode S01/S02/S05, S06 create, content type picker, tag editor, discard guard, collection picker, S02 after back.
- Dev-only driver: temporary Python `c2ui.py` in the system temp folder (not committed).

## Not done (out of scope for C2)

- C3 search/sort/filter logic, C4 settings persistence, C5 share sheet/import/export/billing; no new packages except `url_launcher`; S10 Subscription untouched; no network/link metadata fetch.
- `assets/web-pocket.png` left untracked (pre-existing leftover).

### C3 step 4: `79c743d` - feat(db): add search_history table, DAO and schema dump
- **Hash**: `79c743d`
- **Files**:
  - `drift_schemas/drift_schema_v1.json`
  - `lib/data/database/app_database.dart`
  - `lib/data/database/app_database.g.dart`
  - `lib/data/database/daos/search_history_dao.dart`
  - `lib/data/database/daos/search_history_dao.g.dart`
  - `lib/data/database/tables/search_history.dart`
- **Decisions**: Add `search_history` table (query TEXT PRIMARY KEY NOT NULL COLLATE NOCASE, lastUsedAt UTC ms, index on lastUsedAt DESC); `SearchHistoryDao` upsertRecent/trimTo/deleteByQuery/deleteAll; register DAO in AppDatabase; schema v1 regenerated with drift_dev.
- **Deviations**: None.

### C3 step 5: `f96953e` - feat(data): add search, sort and filter queries and repositories
- **Hash**: `f96953e`
- **Files**:
  - `lib/app/providers/repository_providers.dart`
  - `lib/data/database/daos/collection_dao.dart`
  - `lib/data/database/daos/item_dao.dart`
  - `lib/data/database/daos/item_dao.g.dart`
  - `lib/data/database/daos/tag_dao.dart`
  - `lib/data/dummy/dummy_search.dart`
  - `lib/data/models/item_filter.dart`
  - `lib/data/models/search_query.dart`
  - `lib/data/models/sort_order.dart`
  - `lib/data/repositories/collection_repository.dart`
  - `lib/data/repositories/drift_collection_repository.dart`
  - `lib/data/repositories/drift_item_repository.dart`
  - `lib/data/repositories/drift_search_history_repository.dart`
  - `lib/data/repositories/drift_tag_repository.dart`
  - `lib/data/repositories/item_repository.dart`
  - `lib/data/repositories/search_history_repository.dart`
  - `lib/data/repositories/support/item_read_queries.dart`
  - `lib/data/repositories/tag_repository.dart`
- **Decisions**: SQL LIKE with `% _ \` escaping (ESCAPE, no FTS5); multi-term AND over title/url/source/description/tag/collection; CASE relevance (title then tag then other), ties createdAt DESC, id ASC; limit 200; ItemSort/CollectionSort/ItemFilter/DateSavedFilter/SearchQuery models; `mostItems` via COUNT GROUP BY; top tags by usage; search history repo caps 10 and dedupes case-insensitively; read queries moved to `support/item_read_queries.dart` to keep repository under 300 lines.
- **Deviations**: Added `DateSavedFilter` (any/today/7/30 days) to match the mockup accordion; `SearchQuery.sort` overrides relevance when explicitly set; empty text + filters returns filtered items, empty text no filters returns nothing.

### C3 step 6: `2db78d5` - feat(providers): wire search, sort and filter state into Riverpod notifiers
- **Hash**: `2db78d5`
- **Files**:
  - `lib/features/collections/providers/collections_providers.dart`
  - `lib/features/home/providers/home_providers.dart`
  - `lib/features/library/providers/library_providers.dart`
  - `lib/features/search/providers/search_providers.dart`
- **Decisions**: AutoDispose NotifierProviders hold per-screen-session state: `homeFilterProvider`, `savedListProvider`, `collectionsSortProvider`, `collectionListProvider`, `searchControllerProvider`; S07 debounce 250 ms in notifier, history recorded on submit and result open only; `filteredItemsProvider` family reads `watchAll`/`watchByCollection`; `searchResultsProvider` calls `repo.search`; S02 grid toggle stays local TODO(logic).
- **Deviations**: None.

### C3 step 7: `329ff4f` - feat(search): wire S07 search screen with results, history and filters
- **Hash**: `329ff4f`
- **Files**:
  - `lib/app/navigation/app_navigator.dart`
  - `lib/core/constants/strings/search_strings.dart`
  - `lib/core/constants/strings/shared_strings.dart`
  - `lib/features/search/presentation/search_screen.dart`
  - `lib/features/search/presentation/widgets/search_filter_accordion.dart`
  - `lib/features/search/presentation/widgets/search_initial_state.dart`
  - `lib/features/search/presentation/widgets/search_input_field.dart`
  - `lib/features/search/presentation/widgets/search_result_tile.dart`
- **Decisions**: S07 uses controlled input/results, real recent searches and suggestions (top tags + content types) replacing dummy_search; accordion controlled (types/date/collection only), Clear/Apply; row menu on SearchResultTile; tune icon opens S07 with accordion expanded; S04 opens scoped S07; AppNavigator `openFiltersExpanded` added.
- **Deviations**: S07 initial prompt/suggestions/recent layout, no-results copy and row menu are INVENTED; date filter and scope chip copy INVENTED; `shared_strings` gained clearSearchTooltip.

### C3 step 8: `8bddec2` - feat(ui): wire sort and filter chips on S01-S04 to providers
- **Hash**: `8bddec2`
- **Files**:
  - `lib/core/constants/strings/collection_details_strings.dart`
  - `lib/core/constants/strings/collections_strings.dart`
  - `lib/core/constants/strings/home_strings.dart`
  - `lib/core/constants/strings/saved_strings.dart`
  - `lib/core/utils/sort_labels.dart`
  - `lib/core/widgets/sort_options_sheet.dart`
  - `lib/core/widgets/tag_chip.dart`
  - `lib/features/collections/presentation/collection_details_screen.dart`
  - `lib/features/collections/presentation/collections_screen.dart`
  - `lib/features/collections/presentation/widgets/collection_details_body.dart`
  - `lib/features/collections/presentation/widgets/collection_items_toolbar.dart`
  - `lib/features/collections/presentation/widgets/collections_section_controls.dart`
  - `lib/features/home/presentation/home_screen.dart`
  - `lib/features/library/presentation/saved_screen.dart`
  - `lib/features/library/presentation/widgets/saved_list_toolbar.dart`
- **Decisions**: S01/S02/S04 chips map each non-All option to its ItemType filter with provider-held state and counts; S02/S03/S04 sort menus use shared `SortOptionsSheet`; S04 filters/sort/search scoped to collection; empty filtered collection shows no-results state; `TagChip` gained optional prefix; `SortOptionsSheet` and `sort_labels` added; `_CollectionDetailsBody` split to widget file for line limit.
- **Deviations**: S03 sort copy/ordering uses mockup label "Recently Updated" for the newest option; sort sheet and no-results copy INVENTED; sort options for S02/S04 Newest/Oldest/Title A-Z/Title Z-A INVENTED copy.

### C3 step 9: `8be51a2` - test(search): cover search, sort, filter, history, performance and widgets
- **Hash**: `8be51a2`
- **Files**:
  - `test/search_performance_test.dart`
  - `test/search_test.dart`
  - `test/search_widget_test.dart`
- **Decisions**: Unit tests for search fields/AND/case/relevance/escaping/empty/scope/sort/limit/filters/date; collection and tag sorts; history dedupe/limit/remove/clear; EXPLAIN QUERY PLAN and 5,000 item/50 collection perf assertions; 11 widget tests for debounce, history, S01/S02 chips/sort, S03 sort, S04 scope chip and S07 row menu. Full suite 161 tests passes on host.
- **Deviations**: File length rule (~300 lines) applies to lib files: `test/search_test.dart` 567 and `test/search_widget_test.dart` 400 lines are kept together as single feature test files.
# Batch C3 - SEARCH, SORT and FILTERS

## Scope and branch

- Branch: `logic/c3-search-sort-filter` (local only, never pushed).
- Part 0: analyzed and tested the branch, explained commit `e171937` (`chore(build): disable Kotlin incremental compilation`, only `android/gradle.properties`, `kotlin.incremental=false` workaround for "Could not close incremental caches" when compiling `url_launcher_android`; not a behavioural hack, kept), fixed the `(this commit)` placeholder (`bfa8797`), and ran a clean debug build after `flutter clean` / `flutter pub get`.
- Part 1: split oversized files with zero visual change (`e6e40cb`) and ran the C2 visual pass at 411dp light (11 screens viewed, see table); fixed the duplicate-warning dialog and re-viewed it. No other visual bugs found.
- Part 3: wired S07 and S01-S04 search/sort/filter/history to Riverpod notifiers and Drift queries. All C3 `TODO(logic)` markers removed (only the pre-existing S02 grid marker remains).

## C3 commits (local)

| Hash | Message | Notes |
| --- | --- | --- |
| `bfa8797` | docs: fix build log hash placeholder | Step 0 item 5; replaced placeholder with `398e927`. |
| `e6e40cb` | refactor(ui): split oversized files (zero visual change) | Part 1 cleanup before C3 edits. |
| `79c743d` | feat(db): add search_history table, DAO and schema dump | Step 4: `search_history` table (query NOCASE PK, lastUsedAt UTC ms, index), DAO, AppDatabase registration, regenerated `drift_schemas/drift_schema_v1.json`. |
| `f96953e` | feat(data): add search, sort and filter queries and repositories | Step 5: models (`ItemFilter`, `DateSavedFilter`, `SearchQuery`, `ItemSort`, `CollectionSort`), DAO queries (LIKE ESCAPE, CASE relevance, limit 200; collection mostItems; top tags), repositories, `ItemReadQueries` split, removed `dummy_search.dart`. |
| `2db78d5` | feat(providers): wire search, sort and filter state into Riverpod notifiers | Step 6: autoDispose notifier state for S01/S02/S03/S04/S07; 250 ms debounce; history recording rules; S02 grid stays local. |
| `329ff4f` | feat(search): wire S07 search screen with results, history and filters | Step 7: controlled S07 input/results, real recents + suggestions, accordion controlled, row menu, scope chip, tune icon opens expanded, navigator helper. |
| `8bddec2` | feat(ui): wire sort and filter chips on S01-S04 to providers | Step 8: chip filters + counts, sort sheets/labels, S04 scoping, empty-filtered state, `TagChip` prefix, `SortOptionsSheet`, `sort_labels`, split `collection_details_body.dart`. |
| `8be51a2` | test(search): cover search, sort, filter, history, performance and widgets | Step 9: unit, performance and widget tests; full suite 161/161 passes on host. |
| `daa7e77` | docs(c3): update architecture, build log and previews | Step 10: this section, `ARCHITECTURE.md`, `docs/c3_previews/` (52 check images + 11 visual pass images). |

Step 3 (bug fixes before data work) had no bug to fix, so no `fix(...)` commit was made. Deviations are recorded in each step entry above (added `DateSavedFilter`, `SearchQuery.sort` override, S03 newest option label "Recently Updated", S07/S04 INVENTED copy and row menu).

## Visual pass (Part 1, 411dp light, images viewed)

| Screen / state | Image | Result |
| --- | --- | --- |
| S01 Home | `docs/c3_previews/visual_pass/411_light/home.png` | OK, no change |
| Collection picker sheet | `docs/c3_previews/visual_pass/411_light/collection_picker.png` | OK |
| Tag editor sheet | `docs/c3_previews/visual_pass/411_light/tag_editor.png` | OK |
| S06 validation errors | `docs/c3_previews/visual_pass/411_light/s06_errors.png` | OK |
| S06 edit | `docs/c3_previews/visual_pass/411_light/s06_edit.png` | OK |
| Discard guard | `docs/c3_previews/visual_pass/411_light/discard_guard.png` | OK |
| Duplicate URL warning | `docs/c3_previews/visual_pass/411_light/duplicate_warning.png` | Fixed wrong dialog, re-viewed correct dialog |
| Collection options sheet | `docs/c3_previews/visual_pass/411_light/collection_options.png` | OK |
| Collection delete confirm | `docs/c3_previews/visual_pass/411_light/collection_delete_confirm.png` | OK |
| Item delete confirm | `docs/c3_previews/visual_pass/411_light/item_delete_confirm.png` | OK |
| SnackBar | `docs/c3_previews/visual_pass/411_light/snackbar.png` | OK |

C3 check screenshots are under `docs/c3_previews/c3_checks/{light,dark,keyboard_360}/` (52 images). Viewed during this run: all `light/` images listed in the checks below, `dark/dark_s01_home.png`, `dark/dark_s07_initial.png`, `dark/dark_s07_results.png`, and `keyboard_360/kb_360_home.png`, `keyboard_360/kb_360_s07_keyboard.png`; a dark S04 view confirmed dark surfaces. Not re-viewed: `kb_360_s07_keyboard_closed.png` (same bytes as keyboard shot because the keyboard was already hidden), old superseded `c6_result_menu_*` and `c8_*` duplicate frames.

## Schema, indexes, EXPLAIN, performance

- Schema v1 edited in place (still pre-release): new table `search_history(query TEXT PRIMARY KEY NOT NULL COLLATE NOCASE, last_used_at INTEGER NOT NULL)` with index `idx_search_history_last_used_at(last_used_at DESC)`. Dump: `drift_schemas/drift_schema_v1.json`. Existing indexes unchanged: `idx_items_collection_id`, unique `items.normalized_url` index, unique collection name index, `item_tags` PK.
- EXPLAIN QUERY PLAN (from `test/search_performance_test.dart`):
  - Search: `SCAN items | SEARCH collections USING INDEX sqlite_autoindex_collections_1 (id=?) LEFT-JOIN | CORRELATED SCALAR SUBQUERY 1 | SEARCH item_tags USING COVERING INDEX sqlite_autoindex_item_tags_1 (item_id=?) | SEARCH tags USING INDEX sqlite_autoindex_tags_2 (id=?) | USE TEMP B-TREE FOR ORDER BY`.
  - Filtered/sorted list: `SEARCH items USING INDEX idx_items_collection_id (collection_id=?) | SEARCH collections USING INDEX sqlite_autoindex_collections_1 (id=?) LEFT-JOIN | USE TEMP B-TREE FOR ORDER BY`.
- Measured on host (warm, 5,000 items / 50 collections): `search("design")` 20 ms (200 rows cap), `search("design note")` 28 ms (200 rows), filtered list 27 ms (14 rows), `watchAll` 66 ms (5,000 rows), sorted `watchAll` 82 ms. Test asserts multi-term < 100 ms and filtered list < 100 ms.

## Per-screen wiring and interpretation

- **S07 Search**: real SQL search on typing (250 ms debounce in notifier) and on submit; initial state = real recent searches + TOP TAGS + CONTENT TYPES suggestions from top tags and item counts (dummy removed); row opens S05 and records history; row menu reuses `ItemActionMenu`; accordion controlled (Content Type / Date Saved / Collection only), Clear resets applied+draft filters, Apply applies draft; clear icon clears text; opened from S01-S03 tune icon with accordion expanded, from S04 scoped with one removable scope chip. INVENTED: initial prompt/suggestion section layout, no-results copy/state, scope chip using `TagChip(prefix: '')`, row menu on search result, date filter and copy, S07 filter accordion state/copy. Screens: `c1_s07_initial.png`, `c5_scoped_open.png`, `dark_s07_initial.png`, `dark_s07_results.png`.
- **S01 Home**: quick type chips filter the Recently Saved preview provider-side (`homeFilterProvider`); All clears type filter. Chip to type mapping: All=none, Links=website, Social=socialPost, Videos=video, Images=image, Articles=article, Notes=note, Other=custom. INVENTED: none new. Screens: `c4_s01_links_chip.png`, `dark_s01_home.png`.
- **S02 Saved**: chips + count filter items via `savedListProvider`; sort menu (Newest / Oldest Saved / Title A-Z / Title Z-A) via shared `SortOptionsSheet`; grid toggle stays local `TODO(logic)`. Chips map as on S01. INVENTED copy: sort option labels/sheet. Screens: `c4_s02_links_chip_count.png`, `c3_s02_sort_sheet.png`, `c3_s02_title_az.png`, `c3_s02_oldest.png`.
- **S03 Collections**: sort menu Name A-Z / Recently Updated (newest) / Most items using `CollectionSort`; `mostItems` uses joined COUNT/GROUP BY. INVENTED: sort sheet presentation; newest option uses mockup label "Recently Updated". Screens: `c3_s03_default.png`, `c3_s03_sort_sheet.png`, `c3_s03_most_items.png`, `c3_s03_name_az.png`.
- **S04 Collection details**: chips/sort/search scoped to the collection; search field and tune icon open S07 with a removable scope chip; empty filtered collection shows the no-results state, not the empty-collection state; sort menu Newest/Oldest Saved/Title A-Z/Title Z-A (copy INVENTED). Screens: `c5_s04_before_search.png`, `c5_scoped_open.png`, `c5_scoped_design.png`, `c5_scope_removed.png`, `c3_s04_sort_sheet.png`, `c3_s04_title_za.png`, `c3_s04_oldest.png`.
- **Shared**: `TagChip` optional `prefix`; `SortOptionsSheet<T>`; `sort_labels.dart`; strings only via `app_strings`; no new packages; widgets never touch Drift.

## Emulator checks (seeded debug build, 1080x2400@420 = 411dp)

| # | Check | Result | Screens |
| --- | --- | --- | --- |
| 1 | Search by title word, tag, collection name, URL, two words, literal "100%" | PASS - "finance" -> Complete Guide to Personal Finance; "Flutter" -> Flutter Development Tutorial (tag match); "Design Systems" -> 3 AND matches; "designsystems.io" -> Color Tokens; "design system" -> 3 matches title-first; "100%" -> No results (no seeded item has literal 100%; escaping covered by unit test). | `light/c1_title_finance.png`, `c1_tag_flutter.png`, `c1_collection_design_systems.png`, `c1_url_designsystems.png`, `c1_two_word_design_system.png`, `c1_literal_100_percent.png` |
| 2 | History persists after force-stop; remove one; clear all | PASS - submit "design", "flutter"; force-stop + relaunch -> both recent; removed "flutter" -> only "design"; Clear all -> empty state with suggestions. | `light/c2_recent_before_restart.png`, `c2_recent_after_force_stop.png`, `c2_recent_after_remove_one.png`, `c2_recent_after_clear_all.png` |
| 3 | Every sort option on S02/S03/S04 | PASS (spot checks) - S02 sheet shows all 4 options; Title A-Z and Oldest Saved reorder list; S03 sheet shows Name A-Z / Recently Updated / Most items; Most items puts Reading List (12) first; Name A-Z reorders; S04 sheet shows all 4; Title Z-A and Oldest Saved reorder. Full permutation order verified by host unit tests; not every option was individually selected on the device. | `light/c3_s02_sort_sheet.png`, `c3_s02_title_az.png`, `c3_s02_oldest.png`, `c3_s03_sort_sheet.png`, `c3_s03_most_items.png`, `c3_s03_name_az.png`, `c3_s04_sort_sheet.png`, `c3_s04_title_za.png`, `c3_s04_oldest.png` |
| 4 | S01/S02 chips filter + counts | PASS (Links spot check) - S01 Links shows only Website rows; S02 Links shows 5 items and All restores count. Other chip types covered by widget tests. | `light/c4_s01_links_chip.png`, `c4_s02_links_chip_count.png`, `c4_s02_all_count.png` |
| 5 | Scoped S04 search + remove chip | PASS - S04 tune opens S07 with Reading List chip and expanded accordion; "design" returns only scoped result; removing chip widens results. | `light/c5_s04_before_search.png`, `c5_scoped_open.png`, `c5_scoped_design.png`, `c5_scope_removed.png` |
| 6 | Favorite from search result updates in place / S02 | PASS on result: menu changes Add to Favorites -> Remove from Favorites in place; S02 cross-screen update verified by widget test `favorite live update`, not separately viewed on device. | `light/c6_results.png`, `c6_menu_before.png`, `c6_after_favorite.png`, `c6_menu_after.png` |
| 7 | Keyboard at 360x640, font scale 1.3 on S07 | PASS (dark capture) - search field, clear/filter icons, type chips and two result rows stay above IME; list scrolls. Captured in dark mode because night mode was still on; light 360 not repeated. | `keyboard_360/kb_360_home.png`, `kb_360_s07_keyboard.png` |
| 8 | Predictive/system back S07->S04 and S05->S04 | PASS - system BACK from S07 returns to S04; from S05 returns to S04. Edge-swipe was not used because the emulator AVD is in 3-button navigation mode. | `light/c8_s05_open_clean.png`, `c8_back_from_s05_clean.png` (S04 after back) |
| 9 | Airplane mode search | PASS - airplane icon visible; scoped "finance" search returns Complete Guide to Personal Finance with no crash/network. | `light/c9_airplane_search.png` |

Emulator reset: `wm size reset`, `wm density reset`, `font_scale 1.0`, `cmd uimode night no`, airplane mode off, IME re-enabled, debug package uninstalled. Temp scripts (`c3ui.py`, `visual_flow.py`, `dup_shot.py`, `c3_flow*.py`, temp DB/logs/screens) deleted.

## Tests and TODO audit

- Host tests: `flutter analyze` No issues; `flutter test` 161/161 pass (includes 130 pre-existing tests). New: `test/search_test.dart`, `test/search_performance_test.dart`, `test/search_widget_test.dart`. Device instrumentation tests: none (project has no `integration_test`); emulator checks above were manual via adb.
- Remaining `TODO(logic)` by batch: C4 Settings rows (14 in `settings_screen.dart`), C5 share sheet (3: `collection_details_body.dart:73`, `item_action_menu.dart:106`, `content_actions_row.dart:38`), S10 subscription/billing (4: `subscription_footer.dart` x2, `subscription_screen.dart` x2), plus the kept S02 grid layout stub (`saved_screen.dart:147`, undesigned). C3 search/sort/filter/history has none.

## Release APK size

- C2 release (no flag): 58,045,105 bytes.
- C3 release (no flag): 58,290,865 bytes. Delta +245,760 bytes (+0.23 MB), from added Dart code/strings; no new plugins or assets. Debug APK (seeded, not a release artifact): 201,493,774 bytes.

## Not done / caveats

- C2 visual pass was completed at 411dp light only; C2 dark and 360x640 passes were not re-run in this turn (C2 batch previews already exist under `docs/c2_previews/`). S01 empty-state CTA check with a no-seed build was not repeated this turn.
- On-device coverage was spot checks: only the Links chip was tapped on S01/S02, and S03/S04 sort sheets were checked via selected options + screenshots; all permutations are covered by unit/widget tests.
- `test/search_test.dart` (567 lines) and `test/search_widget_test.dart` (400 lines) exceed ~300 lines; the limit was applied to `lib/` files only.
- Dark S03 sort sheet was not captured; keyboard check 7 was captured in dark mode only; C9 airplane check landed in scoped S07 (Reading List chip present).

### C3 step 10: `daa7e77` - docs(c3): update architecture, build log and previews
- **Hash**: `daa7e77`
- **Files**: `docs/ARCHITECTURE.md`, `docs/BUILD_LOG.md`, `docs/c3_previews/` (visual pass 411_light, c3_checks/light, dark, keyboard_360)
- **Decisions**: Recorded C3 architecture (LIKE ESCAPE search, CASE relevance, filters, SQL sorts, search_history table, notifier state, EXPLAIN/perf numbers, 161 tests), the C3 build log section, and every viewed screenshot.
- **Deviations**: C2 visual pass dark/360 and no-seed S01 empty-state CTA recheck were not repeated; on-device checks were spot checks (documented in the log).

---

# Batch C4 - Settings persistence, backup/restore, S09 rows

## Step 0 - Pre-flight

- `logic/c3-search-sort-filter` was clean (only untracked `assets/web-pocket.png`).
  `main` was merged `--no-ff` as `42856f1 merge: C3 search, sort and filters`;
  branch `logic/c4-settings-backup` was created from `main`.
- Pre-change baseline: `flutter analyze` clean, `flutter test` 161/161 pass.
- Dependencies added (only the three allowed): `shared_preferences 2.5.6`,
  `file_picker 13.6.3`, `package_info_plus 10.2.2`. `flutter pub get` resolved
  them together with a `material_ui` lock bump 1.12.0 -> 1.14.0 and
  `cupertino_ui 1.1.7 -> 1.1.8`; `pubspec.lock` was refreshed in commit
  `ad3c38f`. `flutter build apk --debug` and `--release` both succeed.
- Merged release manifest (before C4 changes): NO INTERNET permission, no
  storage/media/location permissions; only the auto-added
  `com.craftlineinteractive.webpocket.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
  self-permission. `<queries>`: PROCESS_TEXT and VIEW http/https. The app makes
  no network requests of its own (no HTTP client or image fetch in `lib/`).
- `android:allowBackup` was unset; set to `false` in commit `c8aa6b4`.
- `showLicensePage` IS exported by `material_ui` 1.14.0; About uses it.
- `file_picker` 13.6.3 API is static: `FilePicker.pickFile()` (any file) and
  `FilePicker.saveFile(fileName:, bytes:, mimeType:)`; confirmed working on
  the emulator DocumentsUI (save and open dialogs).
- `drift_flutter` stores the DB at `getApplicationDocumentsDirectory()/
  web_pocket.sqlite`; `-wal`/`-shm` are read when present. On the emulator the
  DB runs in rollback-journal mode, so the sheet shows `db <size> · WAL 0 B ·
  SHM 0 B` (the code still measures all three files).

### S09 inventory

| S09 row (mockup label) | TODO before | Behaviour now | Class |
|---|---|---|---|
| Theme | Theme row tap | Option sheet (System Default / Light / Dark) via `SortOptionsSheet`; live `MaterialApp.themeMode`; persisted | IMPLEMENT |
| App Appearance | App Appearance tap | No-op (no designed options). `TODO(logic)` kept | STUB (NEEDS DECISION) |
| Backup & Restore | Backup row tap | INVENTED sheet with Export Backup / Import Backup | IMPLEMENT |
| Import Content | Import row tap | Pick file (any) -> size check 50 MB -> `compute` validate -> one-transaction Merge -> result sheet | IMPLEMENT |
| Export Content | Export row tap | Build JSON in data layer -> saveFile with `web-pocket-backup-YYYYMMDD-HHmm.json` | IMPLEMENT |
| Storage Management | Storage row tap | INVENTED sheet: real db+wal+shm sizes, cache size, item/collection/tag counts; refreshed on open | IMPLEMENT |
| Clear Cache | Clear Cache tap | Confirm with size -> delete temp dir entries -> row refreshes; "Cache is already empty." when 0 | IMPLEMENT |
| Privacy | Privacy row tap | INVENTED factual sheet + Privacy policy row from `AppConfig.privacyPolicyUrl` | INFO-ONLY |
| Permissions | Permissions tap | INVENTED factual sheet (no permissions requested) | INFO-ONLY |
| Data Management | Data Management tap | INVENTED sheet -> destructive confirm -> wipes 5 tables in one transaction | IMPLEMENT |
| Notifications switch | switch, visual only | Visual switch only, `TODO(C6)`; not persisted | STUB (C6) |
| Help & Support | Help row tap | INVENTED sheet: help URL + support email from `AppConfig`; empty = "Not available yet" | INFO-ONLY |
| Send Feedback | Feedback row tap | INVENTED sheet: `mailto:` via url_launcher from `AppConfig.supportEmail`; empty = "Not available yet" | INFO-ONLY |
| Rate This App | Rate row tap | Opens `https://play.google.com/store/apps/details?id=com.craftlineinteractive.webpocket` via url_launcher | IMPLEMENT |
| About | About row tap | INVENTED sheet: name, version, build (`package_info_plus`), Open source licenses (`showLicensePage`) | INFO-ONLY |

Switches in S09: only the Notifications switch. No other switch exists.

### Plan and commits (local only)

1. `76933d4` chore(deps): add shared_preferences, file_picker, package_info_plus
2. (skipped) fix(ui): no C2/C3 bug needed a fix commit
3. `33cf897` feat(settings): settings repository, theme persistence, sort persistence
4. `c237441` feat(backup): backup format, export and import in the data layer
5. `ad3c38f` feat(settings): wire theme, backup, storage, cache, delete-all rows
6. `18f8060` feat(settings): add privacy, permissions, help, feedback, rate and about sheets
7. `c8aa6b4` chore(android): disable auto backup
8. `d6ee38e` test: cover settings persistence, backup format, import/export flows and S09 UI
9. `ae625ea` (extra) fix(settings): honest empty cache, delete-all warning and unavailable link feedback
10. docs commit (this section)

## Part 1 - C3 verification gaps

Visual review at 411dp and 360x640 (light and dark) of C2/C3 components and
S07 / sort sheets found NO bug that needed a fix commit 2. Screenshots are in
`docs/c4_previews/part1/{411_light,411_dark,360_light,360_dark,checks}/`.

| Area | Theme | Size | Issue | Status |
|---|---|---|---|---|
| S02/S03/S04 sort sheets, S07 results/initial/accordion/scoped, S06 edit/errors/discard, collection picker, tag editor, collection options, confirm dialogs, SnackBar | light + dark | 411dp + 360x640 | none found | closed (no change) |
| Collection picker subtitle shows "1 items saved" | light | 411dp | minor copy grammar, pre-existing C2 | open, not fixed (out of scope) |

Device checks on the seeded debug build (`emulator-5554`, 1080x2400@420 =
411dp, reseeded after `pm clear`):

- S02 type chips (all 8 counts, All 30): All 30, Links 5, Social 3, Videos 3,
  Images 3, Articles 8, Notes 6, Other 2 - match seed data.
- S01 chips: Links 3 shown of 5 (Recently Saved preview), Social 3, Videos 3,
  Images 3, Articles 3, Notes 3, Other 2; no overflow.
- S02 sorts (All): Oldest Saved -> "Comprehensive Architecture Guide...",
  Title A-Z -> "A Practical Guide to Offline-First Mobile Architecture",
  Title Z-A -> "Useful Productivity Techniques", Recently Saved -> "Minimal
  Workspace Inspiration".
- S03 sorts: Name A-Z -> Design Systems, Flutter Notes, Inspiration...; Most
  items -> Reading List, Inspiration, Design Systems, Watch Later...; Recently
  Updated -> Reading List, Inspiration, Work Resources, Watch Later.
- S04 sorts: Oldest Saved -> Comprehensive Architecture Guide; Title A-Z ->
  Annotated Library Shelf Diagrams; Title Z-A -> Useful Productivity
  Techniques; Recently Saved -> Complete Guide to Personal Finance.
- S07 Date Saved proven: query "inspiration" Any Time = 6 results; Today =
  only "Minimal Workspace Inspiration". The "Last 7 Days" chip was not tapped
  on device (covered by unit tests).
- Favorite from a search result: "Useful Design Resources" added to favorites
  from the S07 result menu; S02 menu then shows "Remove from Favorites".
- Fresh no-seed release install: S01 shows "No saved content yet" + Save new
  content CTA + "My Collections".

Images viewed during Part 1: most of `411_light` (sort sheets, S07 results,
S06 edit, item menu, sheets, picker, tag editor, confirm dialogs), samples of
`411_dark` (S03 sort sheet, S07 accordion), and `360_light`/`360_dark` samples
(S06 error, discard dialog, collection picker, tag editor, S02/S04 sort
sheets, item action menu, collection options, S02 sort sheet, S07 results).
Not every captured image was viewed individually.

## Part 2 - Settings persistence

- `SettingsRepository` pure-Dart interface; `SharedPrefsSettingsRepository`
  keys `web_pocket.settings.theme_mode`, `web_pocket.settings.saved_sort`,
  `web_pocket.settings.collections_sort`; unknown values fall back to defaults.
- `main.dart` awaits `SharedPreferences.getInstance()`, builds the repository
  and overrides `settingsRepositoryProvider`; `SettingsController` reads it
  synchronously in `build()`, so the saved theme applies on the first frame
  (no flash). `MemorySettingsRepository` is the default so widget tests need
  no platform channel.
- Theme sheet uses the shared `SortOptionsSheet` (optional `title` added).
- S02 saved sort and S03 collections sort persist; S04 sort, chips and search
  state remain per session. Notifications switch is not persisted (`TODO(C6)`).

## Part 3 - Backup and restore

- Format and import rules are documented in `docs/BACKUP_FORMAT.md`.
- Pure-Dart validation (`lib/data/backup/backup_validation.dart`) runs off the
  UI thread via `compute(validateBackupJson, text)`; the UI passes the result
  to `importValidated`, so parsing runs once. `importJson` = validate +
  `importValidated` for tests.
- Implementation decisions found while testing:
  - A URL is optional for every item type. Seed data has image items with
    `url: null`, so a required URL would drop valid exported records.
  - Duplicate normalized URLs are skipped and counted as duplicates (unique
    index `items.normalized_url`); otherwise a merge into a library that
    already has the same URL with a different id would roll back.
  - Items are inserted in one batch (tags pre-created first) when no test hook
    is set; the `debugAfterItemInsert` path inserts one by one for the
    rollback test. 5,000-item import runs under 2 s on the host.
- Import mode is Merge only. Replace-all and other formats (CSV, HTML,
  browser bookmarks) are NOT designed in the mockup and are not implemented:
  NEEDS DECISION.
- Export of an empty library is allowed and writes empty arrays.
- Result sheet: Items added / Duplicates skipped / Invalid records skipped /
  Collections created / Tags created.
- Delete All Data confirm states it cannot be undone and suggests exporting a
  backup first.

## Part 4 - S09 rows and info sheets

- Storage sheet: real `web_pocket.sqlite`, `-wal`, `-shm` sizes (paths from
  `getApplicationDocumentsDirectory()`), temporary directory size and counts.
- Clear cache: deletes entries in `getTemporaryDirectory()` only; when the
  cache is 0 B the row is shown as `0 B` and tapping shows "Cache is already
  empty." without a dialog.
- Data management: deletes `item_tags`, `items`, `tags`, `collections`,
  `search_history` in one transaction; settings are kept.
- INVENTED components: Backup & Restore sheet, Import result sheet, Storage
  sheet, Data Management sheet, Settings info sheets (Privacy, Permissions,
  Help, Feedback, About), SettingsActionRow, SettingsStatRow, and the shared
  `SortOptionsSheet` title parameter. Screenshots in
  `docs/c4_previews/c4_checks/`: `chk02_backup_sheet.png`,
  `chk04_import_again.png`, `chk06_restore_result.png`,
  `chk07_storage_before.png`, `chk06_data_management.png`,
  `chk08_privacy.png`, `chk08_permissions.png`, `chk08_help.png`,
  `chk08_feedback.png`, `chk08_about.png`, `chk09_360_*`.
- Privacy copy claims and evidence (every claim in the sheet):

| Claim in the Privacy / Permissions sheet | Evidence |
|---|---|
| Saved items, collections, tags and search history stay in the local database on this device. | Only storage is the Drift SQLite DB via `drift_flutter` (`lib/data/database/connection.dart`); no sync or upload code exists. |
| There is no account, no analytics and no advertising. | No auth, analytics or ads package in `pubspec.yaml`; no sign-in UI or network client in `lib/`. |
| The app does not request the Android Internet permission and makes no network requests. | Merged release manifest has no `android.permission.*`; the only permission entry is the auto-added `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` self-permission from the AndroidX embedding, which is not requested from the user. `lib/` has no HTTP client; `url_launcher` only starts external intents. |
| A backup is written only to the file location you choose in the system file picker. | `FilePickerBackupFileGateway.saveBackupText` calls `FilePicker.saveFile` with the bytes; no other export path exists. |
| Opening a saved item or a support link hands it to another app. | `openOriginalUrl` and `openExternalUrl` call `launchUrl(..., mode: LaunchMode.externalApplication)`. |
| Web Pocket requests no Android permissions (Permissions sheet: Internet/Storage/Location/Camera/Microphone/Notifications all "Not requested"). | Source manifest `android/app/src/main/AndroidManifest.xml` has no `<uses-permission>`; C4 only added `allowBackup="false"` and a `SENDTO`/`mailto` `<queries>` entry, which grants no permission. |

## Emulator checks (debug builds, 1080x2400@420 = 411dp unless stated)

Seeded build: `/tmp/c4-seeded.apk` (`--dart-define=SEED_SAMPLE_DATA=true`).
No-seed build: `/tmp/c4-unseeded.apk` (plain `--debug`) for the fresh-install
checks. Screenshots: `docs/c4_previews/c4_checks/`.

| # | Check | Result | Screenshots |
|---|---|---|---|
| 1 | Theme persists after force-stop and applies on cold start | PASS - System Default -> Dark; `FlutterSharedPreferences.xml` contains `flutter.web_pocket.settings.theme_mode = dark`; after force-stop + relaunch the app starts dark and the row shows Dark. | `chk01_settings_light.png`, `chk01_theme_sheet.png`, `chk01_settings_dark.png`, `chk01_cold_start_dark.png`, `chk01_settings_dark_restart.png`, `chk01_home_light.png` |
| 2 | Export through the file picker; pull and validate the file | PASS - DocumentsUI save dialog shows `web-pocket-backup-20261222-1504.json`; SAVE writes to `/sdcard/Download/`. Validation script: format/versions ok; backup 30 items / 8 collections / 10 tags / 48 tag links = DB counts 30/8/10/48; no settings/history; all item keys present; URLs http(s); tag names and collection ids valid. | `chk02_backup_sheet.png`, `chk02_save_dialog.png`, `chk02_after_save.png` |
| 3 | Fresh install (no seed): import that file; all screens fill | PASS - Fresh no-seed install: Home empty, Settings 0 B. Import via DocumentsUI: result sheet Items added 30, Duplicates 0, Invalid 0, Collections created 8, Tags created 10; DB 30/8/10/48/0; Home/Saved/Collections filled. | `chk03_home_empty.png`, `chk03_settings_fresh.png`, `chk03_home_filled.png`, `chk03_saved_filled.png`, `chk03_collections_filled.png`, `chk06_restore_result.png` (same sheet; `chk03_import_result.png` was overwritten by a picker screenshot) |
| 4 | Import the same file again: nothing added | PASS - Result sheet Items added 0, Duplicates skipped 30, Collections created 0, Tags created 0; DB remains 30/8/10/48/0. | `chk04_import_again.png` |
| 5 | Corrupt file and non-JSON file: clear error, DB unchanged | PASS - `corrupt.json` and `notes.txt` both show SnackBar "This file is not a valid backup. Nothing was imported."; DB stays 30/8/10/48/0. | `chk05_corrupt.png`, `chk05_notjson.png`, `chk05_after_errors.png` |
| 6 | Delete all data, then import restores everything | PASS - Sheet -> confirm (cannot be undone; export a backup first) -> SnackBar "All data deleted."; DB 0/0/0/0/0; Home empty; import restores 30/0/0/8/10 and DB 30/8/10/48/0. | `chk06_data_management.png`, `chk06_delete_confirm.png`, `chk06_deleted.png`, `chk03_home_empty.png`, `chk06_restore_result.png`, `chk06_restored_home.png` |
| 7 | Storage shows plausible size that grows after adding items; clear cache works | PASS (with note) - Storage sheet: db 88.0 KB, WAL 0 B, SHM 0 B, cache 43.9 KB, 30/8/10. After adding one item via S06: items 31; file size stayed 88.0 KB (SQLite reused free pages inside the existing file). Storage showed 0 B on the fresh install and 88.0 KB after the import. Clear Cache: confirm "Temporary files (43.9 KB)...", row -> 0 B, SnackBar "Cache cleared."; second tap shows "Cache is already empty." | `chk07_storage_before.png`, `chk07_storage_after.png`, `chk07_after_add_item.png`, `chk07_clear_cache_confirm.png`, `chk07_clear_cache_done.png`, `chk07_cache_empty.png` |
| 8 | About, Privacy, Permissions, Feedback (empty config message), Rate | PASS - Privacy facts + Privacy policy row "Not available yet" (tap shows SnackBar); Permissions "Web Pocket requests no Android permissions." + 6 "Not requested"; Help sheet both rows "Not available yet"; Feedback email row "Not available yet" + SnackBar; About: Application Web Pocket, Version 0.1.0, Build 1, Open source licenses opens the license page; Rate opens Chrome (first-run screen; Play listing may 404 because the app is unpublished). | `chk08_privacy.png`, `chk08_privacy_unavailable.png`, `chk08_permissions.png`, `chk08_help.png`, `chk08_help_unavailable.png`, `chk08_feedback.png`, `chk08_feedback_unavailable.png`, `chk08_about.png`, `chk08_licenses.png`, `chk08_rate.png` |
| 9 | 360x640, scale 1.3 on the new sheets, light and dark | PASS (no overflow) - captured Settings, Theme, Backup, Storage, Data Management, About in light and dark (Privacy and Permissions in light only). | `chk09_360_{settings,theme,backup,storage,data_management,about}_{light,dark}.png`, `chk09_360_privacy_light.png`, `chk09_360_permissions_light.png` |
| 10 | Airplane mode: export, import, all rows behave | PASS - Airplane icon on; export wrote `web-pocket-backup-20261222-1528.json`; importing it showed 0 added / 31 duplicates; Storage sheet shows db 88.0 KB, cache 14.9 KB, 31/8/10. Airplane mode turned off afterwards (`airplane_mode_on = 0`). | `chk10_airplane_settings.png`, `chk10_export_snackbar.png` (caught the picker close animation, SnackBar not visible), `chk10_import_result.png`, `chk10_storage.png` |

Screenshots viewed from `c4_checks` during this run: chk01_home_light,
chk01_settings_light, chk01_settings_dark, chk01_theme_sheet,
chk01_settings_dark_restart, chk02_backup_sheet, chk02_save_dialog,
chk03_home_empty, chk03_home_filled, chk03_import_result (picker state),
chk03_picker_state, chk04_import_again, chk05_corrupt, chk05_notjson,
chk06_data_management, chk06_delete_confirm, chk06_restore_result,
chk06_restored_home, chk07_storage_before, chk07_storage_after,
chk07_clear_cache_confirm, chk07_clear_cache_done, chk07_cache_empty,
chk08_privacy, chk08_permissions, chk08_about, chk08_licenses, chk08_help,
chk08_feedback, chk08_rate, chk08_help_unavailable, chk10_airplane_settings,
chk10_export_snackbar, chk10_import_result, chk10_storage,
chk09_360_settings_light, chk09_360_storage_light, chk09_360_about_dark,
chk09_360_data_management_dark, chk09_360_theme_light, chk09_360_theme_dark,
chk09_360_backup_light, chk09_360_backup_dark, chk09_360_privacy_light,
chk09_360_permissions_light, chk09_360_storage_dark, chk09_360_about_light.
Not viewed individually: chk01_cold_start_dark, chk02_after_save,
chk03_settings_fresh, chk03_saved_filled, chk03_collections_filled,
chk05_corrupt2, chk05_notjson2, chk05_after_errors, chk06_deleted,
chk07_after_add_item, chk08_privacy_unavailable, chk08_feedback_unavailable,
chk09_360_settings_dark, chk09_360_data_management_light.

Emulator reset: `wm size reset`, `wm density reset`, `font_scale 1.0`,
`cmd uimode night no`, airplane mode off, downloaded test files removed,
debug package uninstalled. Temp scripts (`c4ui.py`, `c4_step*.py`,
`c4_validate.py`, part1 scripts, logs, pulled DB/backup copies) deleted.

## Tests and TODO audit

- Host: `flutter analyze` No issues; `flutter test` 197/197 pass (161 before
  C4 + 36 new). New files: `test/settings_test.dart` (10),
  `test/backup_test.dart` (16), `test/settings_widget_test.dart` (10).
  Device instrumentation tests: none (project has no `integration_test`).
- Remaining `TODO(logic)` / TODO markers:
  - C5 share sheet (3): `item_action_menu.dart:106`,
    `collection_details_body.dart:73`, `content_actions_row.dart:38`.
  - C6 notifications: `settings_screen.dart:198` `TODO(C6)` (visual switch).
  - C7 billing (4): `subscription_screen.dart:68`, `:191`,
    `subscription_footer.dart:22`, `:31`.
  - Undesigned, kept: S02 grid layout (`saved_screen.dart:147`), S09 App
    Appearance row (`settings_screen.dart:117`, NEEDS DECISION).

## Data-loss and consistency notes

- Uninstall deletes the app-private DB and SharedPreferences; backups are the
  only recovery path.
- `android:allowBackup="false"`: Android auto backup restores DB files without
  WAL/schema coordination; revisit in release prep.
- Backup files are plaintext JSON; they contain all items, collections, tags
  and descriptions. Store them carefully.
- Schema is still v1 (pre-release, edited in place); a future schema change
  needs a migration plus `schemaVersion` handling in backup import.
- Import is all-or-nothing in one transaction; delete-all is one transaction;
  settings survive delete-all.

## NEEDS DECISION

1. `AppConfig.supportEmail`, `privacyPolicyUrl`, `helpUrl`: remain empty; UI
   shows "Not available yet".
2. Backup import "Replace all" mode: not designed, not implemented.
3. Other export/import formats (CSV, HTML, browser bookmarks): not designed.
4. S09 "App Appearance" row: no designed options; kept as a no-op.
5. Play Store listing URL / publication (Rate may 404 until published).
6. Revisit `android:allowBackup="false"` before release.
7. Notifications switch has no feature yet (C6).

## Release APK size

- C3 release: 58,290,865 bytes.
- C4 release (final): 60,355,564 bytes. Delta +2,064,699 bytes (+1.97 MB),
  from the three new plugins' native code and the `material_ui` 1.12.0 ->
  1.14.0 lock bump that `flutter pub get` resolved with them. (After adding
  the packages only, before C4 code, the release APK was 58,782,516 bytes.)
- Final seeded debug APK (not a release artifact): 246,197,333 bytes.

## Not done / caveats

- Check 7: adding one small item did not grow the SQLite file (88.0 KB
  before and after; counts 30 -> 31). Real growth was observed between the
  fresh install (0 B) and after the import (88.0 KB).
- Check 9 dark Privacy/Permissions sheets were not captured at 360x640; all
  new sheets are covered by the widget overflow matrix at 360x640, 412x915
  and 411x851, scale 1.0/1.3, light/dark.
- Export success SnackBar was not visible in the device screenshot
  `chk10_export_snackbar.png` (picker close animation); it is asserted by the
  widget test.
- Rate opened Chrome's first-run screen; the Play listing page itself was
  not reached (app unpublished).
- Not every captured screenshot was viewed individually (list above).

## Commit log entries

### C4 commit 1: `76933d4` - chore(deps): add shared_preferences, file_picker, package_info_plus
- **Files**: `pubspec.yaml` (three packages), `pubspec.lock` (refreshed in `ad3c38f`).
- **Decisions**: only the three allowed packages; `material_ui` lock bump to 1.14.0 accepted.
- **Verified**: `flutter build apk --debug` and `--release` succeed; analyze clean; 161 tests pass.

### C4 commit 3: `33cf897` - feat(settings): settings repository, theme persistence, sort persistence
- **Files**: `lib/data/models/app_settings.dart`, `lib/data/repositories/settings_repository.dart`, `shared_prefs_settings_repository.dart`, `lib/app/providers/settings_providers.dart`, `lib/main.dart`, `lib/app/app.dart`, `lib/features/library/providers/library_providers.dart`, `lib/features/collections/providers/collections_providers.dart`.
- **Decisions**: synchronous `load()` for first-frame theme; `MemorySettingsRepository` default; namespaced keys; persist only theme + S02/S03 sorts.
- **Verified**: analyze clean, 161 tests pass.

### C4 commit 4: `c237441` - feat(backup): backup format, export and import in the data layer
- **Files**: `lib/data/backup/{backup_models,backup_validation}.dart`, `lib/data/repositories/{backup_repository,drift_backup_repository}.dart`, `lib/core/utils/backup_file_name.dart`, `lib/app/providers/repository_providers.dart`.
- **Decisions**: Merge only; validation separate from apply; batch insert path; `debugAfterItemInsert` test hook; duplicate URLs skipped as duplicates; URL optional for all types.
- **Verified**: analyze clean, 161 tests pass.

### C4 commit 5: `ad3c38f` - feat(settings): wire theme, backup, storage, cache, delete-all rows
- **Files**: `lib/core/utils/{format_bytes,settings_labels}.dart`, `lib/data/repositories/{storage_repository,device_storage_repository}.dart`, `lib/data/services/backup_file_gateway.dart`, `lib/app/providers/backup_providers.dart`, `lib/features/settings/presentation/{settings_screen,settings_actions}.dart`, `lib/features/settings/presentation/widgets/{backup_sheet,data_management_sheet,import_result_sheet,settings_action_row,settings_stat_row,storage_sheet}.dart`, `lib/core/widgets/sort_options_sheet.dart`, `lib/core/constants/strings/settings_strings.dart`, removed `lib/data/dummy/settings_snapshot.dart`, `pubspec.lock`.
- **Decisions**: real storage/cache/version values replace dummy snapshot; file gateway behind an injectable interface; App Appearance left as a stub (NEEDS DECISION).
- **Deviations**: `pubspec.lock` included here because it was not committed with the dependency commit.
- **Verified**: analyze clean, 161 tests pass (not rebuilt on device at this commit).

### C4 commit 6: `18f8060` - feat(settings): add privacy, permissions, help, feedback, rate and about sheets
- **Files**: `lib/core/config/app_config.dart`, `lib/core/utils/open_external_url.dart`, `lib/features/settings/presentation/widgets/settings_info_sheets.dart`, `settings_screen.dart`, `settings_actions.dart`, `settings_strings.dart`, `android/app/src/main/AndroidManifest.xml` (mailto queries entry).
- **Decisions**: AppConfig values empty; empty link rows show "Not available yet" and tapping shows the SnackBar; Rate uses Play Store URL from applicationId; About license page via `showLicensePage`.
- **Verified**: analyze clean.

### C4 commit 7: `c8aa6b4` - chore(android): disable auto backup
- **Files**: `android/app/src/main/AndroidManifest.xml` (`android:allowBackup="false"`).
- **Decisions**: disable auto backup (WAL/schema risk), revisit in release prep.
- **Verified**: manifest grep confirms attribute.

### C4 commit 8: `d6ee38e` - test: cover settings persistence, backup format, import/export flows and S09 UI
- **Files**: `test/settings_test.dart`, `test/backup_test.dart`, `test/settings_widget_test.dart`.
- **Decisions**: in-memory Drift + fake storage/gateway providers; `compute` import exercised with `tester.runAsync`; overflow matrix for S09 and all new sheets.
- **Verified**: analyze clean, 194 tests pass.

### C4 extra commit: `ae625ea` - fix(settings): honest empty cache, delete-all warning and unavailable link feedback
- **Files**: `lib/core/constants/strings/settings_strings.dart`, `lib/features/settings/presentation/{settings_actions.dart,widgets/settings_info_sheets.dart}`, `test/backup_test.dart`, `test/settings_widget_test.dart`.
- **Decisions**: empty cache shows "Cache is already empty." without dialog; delete-all confirm suggests exporting first; empty config link rows pop the sheet and show the AppFeedback "Not available yet"; added empty-library export and wipe/import round-trip tests and empty-cache/unavailable-link widget tests.
- **Deviations**: extra commit beyond the 9-commit plan; documented here.
- **Verified**: analyze clean, 197 tests pass; seeded and no-seed debug APKs rebuilt and used for the emulator checks.

### C4 docs commit: `71d28a3` - docs: backup format, architecture, build log
- **Hash**: `71d28a3`
- **Files**: `docs/BACKUP_FORMAT.md`, `docs/ARCHITECTURE.md`, `docs/BUILD_LOG.md`, `docs/c4_previews/` (part1 and c4_checks screenshots).
- **Decisions**: backup format spec, architecture section, this log.
- **Deviations**: none.

## c4_checks files

- `chk01_cold_start_dark.png`
- `chk01_home_light.png`
- `chk01_settings_dark.png`
- `chk01_settings_dark_restart.png`
- `chk01_settings_light.png`
- `chk01_theme_sheet.png`
- `chk02_after_save.png`
- `chk02_backup_sheet.png`
- `chk02_save_dialog.png`
- `chk03_collections_filled.png`
- `chk03_home_empty.png`
- `chk03_home_filled.png`
- `chk03_import_result.png`
- `chk03_picker_state.png`
- `chk03_saved_filled.png`
- `chk03_settings_fresh.png`
- `chk04_import_again.png`
- `chk05_after_errors.png`
- `chk05_corrupt.png`
- `chk05_corrupt2.png`
- `chk05_notjson.png`
- `chk05_notjson2.png`
- `chk06_data_management.png`
- `chk06_delete_confirm.png`
- `chk06_deleted.png`
- `chk06_restore_result.png`
- `chk06_restored_home.png`
- `chk07_after_add_item.png`
- `chk07_cache_empty.png`
- `chk07_clear_cache_confirm.png`
- `chk07_clear_cache_done.png`
- `chk07_storage_after.png`
- `chk07_storage_before.png`
- `chk08_about.png`
- `chk08_feedback.png`
- `chk08_feedback_unavailable.png`
- `chk08_help.png`
- `chk08_help_unavailable.png`
- `chk08_licenses.png`
- `chk08_permissions.png`
- `chk08_privacy.png`
- `chk08_privacy_unavailable.png`
- `chk08_rate.png`
- `chk09_360_about_dark.png`
- `chk09_360_about_light.png`
- `chk09_360_backup_dark.png`
- `chk09_360_backup_light.png`
- `chk09_360_data_management_dark.png`
- `chk09_360_data_management_light.png`
- `chk09_360_permissions_light.png`
- `chk09_360_privacy_light.png`
- `chk09_360_settings_dark.png`
- `chk09_360_settings_light.png`
- `chk09_360_storage_dark.png`
- `chk09_360_storage_light.png`
- `chk09_360_theme_dark.png`
- `chk09_360_theme_light.png`
- `chk10_airplane_settings.png`
- `chk10_export_snackbar.png`
- `chk10_import_result.png`
- `chk10_storage.png`

## Batch C5 - Share-in, share-out, app icon and C4 fixes

### Step 0 pre-flight

- Branch `logic/c4-settings-backup` was clean (only untracked `assets/web-pocket.png`).
  Merged into `main` with `--no-ff` (message `merge: C4 settings and backup`) and
  branch `logic/c5-share-icon` was created from `main`.
- Baseline: `flutter analyze` clean, `flutter test` 197/197 pass.
- `material_ui` is pinned to the exact resolved version `1.14.0` (no caret).
- Added `share_plus 13.3.1` (runtime) and `flutter_launcher_icons 0.14.4` (dev).
  They resolve with Flutter 3.50.1 / Dart 3.14. `flutter build apk --debug`
  (246,295,907 bytes) and `--release` (60,356,492 bytes) both succeeded.
- Icon source `assets/web-pocket.png`: 1254x1254 RGB PNG, no alpha channel,
  solid cream edge color `#FBF8ED`, artwork has a margin (non-background bbox
  x 157-978, y 208-1043), so the adaptive background uses the sampled edge
  color.

### C5 Commit 1 - `cbb533a` `chore(deps): add share_plus and flutter_launcher_icons, pin material_ui`

- **Files**: `pubspec.yaml`, `pubspec.lock`.
- **Decisions**: `material_ui: 1.14.0` exact pin; `share_plus: ^13.3.1`;
  `flutter_launcher_icons: ^0.14.4` under dev_dependencies.
- **Deviations**: none.

### C5 Commit 2 - `5fc9b82` `fix(backup): keep intentional duplicate URLs on import`

- **Finding**: `items.normalizedUrl` has no UNIQUE index. `items.dart` declares
  `@TableIndex(name: 'idx_items_normalized_url', ...)` without `unique: true`
  and `drift_schema_v1.json` records `"unique": false` for that index. The
  "unique index" failure seen in C4 came from the import's own URL dedupe
  (`existingUrls` set in `DriftBackupRepository.importValidated`), not from
  SQLite.
- **Files**: `lib/data/repositories/drift_backup_repository.dart`,
  `test/backup_test.dart`.
- **Decisions**: import now deduplicates by item `id` only; duplicate
  normalized URLs are imported as separate items. No schema change, no
  regeneration of `drift_schemas/`.
- **Deviations**: the round-trip duplicate test is added in Commit 9; the
  existing duplicate-URL test was updated in this commit so the suite passes.

### C5 Commit 3 - `9043c5d` `fix(data): link-requires-URL rule and seed data`

- **Files**: `lib/data/domain/validators.dart` (`requiresUrl(type)`),
  `lib/data/backup/backup_validation.dart`,
  `lib/data/repositories/drift_item_repository.dart`,
  `lib/features/save/presentation/save_form_actions.dart`,
  `lib/data/seed/sample_library_data.dart`, `test/write_widget_test.dart`.
- **Rule**: website, social, video, image and article require a URL in S06, in
  the repository write paths and in backup import validation. Note and custom
  may omit it.
- **Seed fix**: the three image seed rows (`item-04`, `item-15`, `item-26`)
  had `url: null`. They now have `https://images.example.com/...` URLs so the
  seed data follows the rule.
- **Test update**: the item action menu test now uses `item-06` (note without
  URL) for the no-URL case. Unit tests for the rule are added in Commit 9.
- **Deviations**: none.

### C5 Commit 4 - `20b2fe4` `fix(ui): plural helper and backup file notice`

- **Files**: `lib/core/utils/plural.dart` (new), `lib/core/constants/strings/
  {saved,save,shared,settings}_strings.dart`,
  `lib/core/widgets/{collection_card,collection_picker_sheet}.dart`,
  `lib/features/library/presentation/widgets/saved_list_toolbar.dart`,
  `lib/features/save/presentation/widgets/save_collection_section.dart`,
  `lib/features/collections/presentation/widgets/{collection_cover_card,
  collection_grid_card,collection_items_toolbar,collection_stats_strip}.dart`,
  `lib/features/settings/presentation/widgets/backup_sheet.dart`.
- **Plural helper**: `pluralCount(count, singular, plural)` returns
  `1 item` and `N items`. All count labels (saved rows, collection cards,
  cover card, pickers, stats strip, toolbars, semantics) now use it.
  The remaining raw `$collectionCount` is a standalone number pill on S03
  with no unit word.
- **Backup sheet**: added `settingsBackupFileNotice` — the backup file is
  plain, unencrypted JSON with all saved content and must be stored safely.
- **Deviations**: the plural unit test is added in Commit 9.

### C5 Commit 5 - `02100f1` `feat(icon): add app icon, adaptive foreground and launcher assets`

- **Files**: `assets/icon/app_icon.png` (moved from `assets/web-pocket.png`),
  `assets/icon/app_icon_foreground.png`,
  `tools/generate_icon_assets.py`, `docs/icon_preview/icon_preview.png`,
  `pubspec.yaml` (`flutter_launcher_icons` config),
  `android/app/src/main/res/{mipmap-*/ic_launcher.png,
  mipmap-anydpi-v26/ic_launcher.xml,drawable-*/ic_launcher_foreground.png,
  values/colors.xml}`.
- **Source inspection**: 1254x1254 RGB PNG, no alpha. Solid cream background;
  sampled edge color `#FBF8ED`. Artwork is not full-bleed (non-background bbox
  x 157-978, y 208-1043), so the adaptive background uses the sampled edge
  color and the scaled artwork blends into it.
- **Foreground**: `tools/generate_icon_assets.py` (PIL, not shipped) scales the
  source to 62% of a transparent 1024x1024 canvas, centered. The adaptive XML
  uses `adaptive_icon_foreground_inset: 0` so the padding is not doubled.
- **Monochrome**: skipped. The source has no alpha channel and is multi-color
  on an opaque background, so a clean single-color silhouette is not possible.
- **Legacy icons**: flutter_launcher_icons overwrote all five
  `mipmap-*/ic_launcher.png` default Flutter icons.
- **Emulator**: debug APK installed; viewed home screen and app drawer in light
  and dark mode, and the Android 12 splash in light and dark (white/black
  window with the adaptive icon). No clipping; artwork sits inside the safe
  circle. The launcher has no light wallpaper installed, so the wallpaper was
  the stock dark blue one; light and dark system mode were both checked.
- **Preview**: `docs/icon_preview/icon_preview.png` shows circle, squircle and
  rounded-square masks at 48 and 192 px. Viewed: no clipping, good contrast.
- **Deviations**: the launcher app drawer was opened with the `KEYCODE_ALL_APPS`
  key event because swipe gestures did not open it in this emulator image.

### C5 Commit 6 - `ff688e5` `feat(share): native share-in channel, gateway and parser`

- **Files**: `android/app/src/main/AndroidManifest.xml` (ACTION_SEND +
  DEFAULT + `text/plain` intent-filter),
  `android/app/src/main/kotlin/com/craftlineinteractive/webpocket/MainActivity.kt`,
  `lib/data/share/{share_in_gateway,shared_text_parser}.dart`,
  `lib/data/services/share_in_channel_gateway.dart`,
  `lib/app/providers/share_providers.dart`.
- **Native**: method channel `web_pocket/share_in`: `getInitialShare` returns
  `{text, subject}` or null once (pending cleared); `onNewIntent` pushes
  `shareReceived`; `finishShare` calls `moveTaskToBack(true)`. Each share
  intent is consumed once (extras removed, action changed to MAIN, type
  cleared) so rotation/recreate/resume cannot re-deliver it. Other actions,
  non-text/plain types and empty text are ignored. Text is capped at 20,000
  chars. `launchMode=singleTop` is unchanged.
- **Parser**: pure Dart `SharedTextParser` and `ParsedSharedText`; FIRST
  http/https URL, trailing punctuation trimmed, original URL kept and
  normalized copy for duplicate checks; subject/rest text rules; 200/2000
  truncation; no URL -> note.
- **Deviations**: images, files and `ACTION_SEND_MULTIPLE` are not supported
  (NEEDS DECISION). Truncation is silent (tests assert lengths).

### C5 Commit 7 - `feat(share): share-in mode on S06 and navigation handling`

- **Files**: `lib/app/app.dart` (global `appNavigatorKey`, lifecycle observer,
  coordinator start after first frame),
  `lib/app/share/share_in_coordinator.dart`,
  `lib/app/providers/share_in_providers.dart`,
  `lib/features/share/providers/share_in_session.dart`,
  `lib/features/save/presentation/save_content_screen.dart`,
  `lib/features/save/presentation/save_form.dart`,
  `lib/features/save/presentation/save_form_actions.dart`,
  `lib/features/save/presentation/save_form_share_in.dart` (new part).
- **Flow**: share-in opens S06 prefilled through the existing route, type
  preselected and changeable, collection empty, Save/Cancel as today.
  Untouched share-in closes with no discard dialog; an edited one keeps the
  discard confirm.
- **Foreground rule**: cold-start or background shares push S06 over the shell
  and closing it pops S06 then calls `finishShare()` (task moves to the back).
  Shares that arrive while the app is in the foreground push S06 over the
  current screen and close back to that screen without `finishShare()`. The
  foreground state is the lifecycle state seen when the event arrives
  (`AppLifecycleState.resumed` = foreground); the launch share is always
  treated as background.
- **Two intents in a row**: if the open share-in S06 is untouched the content
  is replaced on the same route (revision counter); if edited a new S06 is
  pushed on top. An identical intent (same text and subject) within 1 second
  is ignored. Events before the navigator exists are queued and flushed on the
  first frame.
- **Rule for future batches**: keep this definition unless a later batch asks
  to change it.
- **Emulator smoke (debug)**: cold share via
  `am start -a android.intent.action.SEND -t text/plain --es ...` opened S06
  with the URL prefilled; warm share triggered `onNewIntent` and delivered the
  intent once. One transient cold-start attempt launched from a stale launcher
  app-drawer state was superseded by a SystemUI empty-intent launch; a clean
  force-stop + share launch worked (logged and re-checked in the final
  emulator pass).
- **Deviations**: none.

### C5 Commit 8 - `4c15b05` `feat(share): share-out for items and collections`

- **Files**: `lib/data/share/share_out_gateway.dart` (new pure Dart
  interface), `lib/data/services/share_plus_share_out_gateway.dart` (new
  `share_plus` implementation), `lib/data/share/share_out_text.dart` (new
  pure text builders), `lib/app/providers/share_providers.dart`
  (`shareOutGatewayProvider`), `lib/core/constants/strings/share_strings.dart`
  (new, exported from `app_strings.dart`), `lib/core/widgets/item_action_menu.dart`,
  `lib/features/library/presentation/widgets/content_actions_row.dart`,
  `lib/features/library/presentation/content_details_screen.dart`,
  `lib/features/collections/presentation/widgets/collection_details_body.dart`,
  `lib/features/collections/presentation/collection_details_screen.dart`.
- **Item text**: link-type items (website, social, video, image, article) share
  `Title
URL`; notes and custom items share `Title
Description`; when the
  second line is empty only the title is shared. Subject = title.
- **Collection text** (S04 Share, all items not the filtered list): first line
  is the collection name, then up to 50 lines `- Title (URL)` (URL only when
  present), then `+N more` when truncated. Empty collection: no items, so the
  S04 Share button shows AppFeedback `Nothing to share yet` and does not open
  the share sheet (the builder itself returns just the name).
- **Subject for collections**: collection name (INVENTED; spec defines only
  the item subject).
- **Wiring**: item action menu Share, S05 Share button and S04 collection
  Share all call `shareOutGatewayProvider`; any failure shows AppFeedback
  `Could not share.` (INVENTED copy).
- **TODO(logic)**: three C5 share markers removed; no C5 share stubs remain.
- **Deviations**: none.

### C5 Commit 9 - `30d3e34` `test: add share, parser, plural, icon-free and round-trip tests`

- **Files**: `test/share_test.dart` (new), `test/share_widget_test.dart` (new).
- **Unit tests (25)**: SharedTextParser (URL only, title + URL, URL in the
  middle, trailing punctuation, two URLs, no URL, subject, javascript: text,
  whitespace, over-limit truncation and 20,000 cap, detector types,
  normalizedUrl tracking params), share-out builders (link, note, custom,
  title-only, collection 0/1/50/51), `pluralCount`, link-requires-URL rule
  (requiresUrl, validateUrl, backup validation), and the duplicate-URL backup
  round trip (two items with the same URL survive export -> deleteAllData ->
  import; second import adds 0 and skips 2).
- **Widget tests (14)**: share-in prefilled S06; save then finishShare and no
  leftover route; cancel untouched share-in finishShare; edited share-in
  discard confirm then finishShare; queued event before the navigator exists;
  share while another screen is open returns without finishShare; duplicate
  intent ignored and edited share-in pushes a new S06; untouched share-in
  replaced in place; S05 Share gateway text; item action menu Share gateway
  text for a note; share failure AppFeedback; S04 collection Share text and
  item count; empty collection feedback without opening the sheet; C5 overflow
  matrix for S06 share-in and the item action share menu at 360x640, 412x915,
  411x851, scale 1.0/1.3, light and dark.
- **Test count**: 236 host tests pass (197 prior + 39 new); `flutter analyze`
  clean.
- **Deviations**: none.

