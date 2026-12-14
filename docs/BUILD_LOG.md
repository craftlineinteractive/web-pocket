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
