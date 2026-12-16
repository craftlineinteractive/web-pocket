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
