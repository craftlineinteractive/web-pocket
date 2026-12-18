import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Spacing, radii and elevation tokens from MOCKUP.md sections 3.3-3.5.
///
/// The spacing scale is the exact Tailwind config from `save_new_content`;
/// the role values are the measured usages across the 10 screens.
abstract final class AppSpacing {
  // Scale (FROM HTML: save_new_content tailwind config)
  static const double xxs = 4; // space-xs
  static const double xs = 8; // space-sm
  static const double sm = 12;
  static const double md = 16; // space-md / gutter
  static const double lg = 24; // space-lg
  static const double xl = 32; // space-xl

  // Exact leftover values (B4 tokenization; numbers unchanged)
  static const double x2 = 2;
  static const double x3 = 3;
  static const double x5 = 5;
  static const double x6 = 6;
  static const double x10 = 10;
  static const double x14 = 14;
  static const double x26 = 26;

  // Role values
  /// 20px - horizontal padding on every scrolling screen (`px-5`).
  static const double screenPadding = 20;

  /// 44px - status bar block (`h-11`).
  static const double statusBarHeight = 44;

  /// 20px between page sections (`space-y-5`).
  static const double sectionGap = 20;

  /// 10px between saved rows (`space-y-2.5`).
  static const double listGap = 10;

  /// 12px in 2-column grids (`gap-3`).
  static const double gridGap = 12;

  /// 80px reserved above the bottom navigation for scrolling content.
  static const double bottomNavClearance = 80;

  /// 68px - S01/S02 bottom navigation height (`h-[68px]`).
  static const double bottomNavHeight = 68;

  // Control heights (B4 shape language: primary/secondary 52, compact 44)
  static const double searchFieldHeight = 46;
  static const double chipHeight = 32;
  static const double primaryButtonHeight = 52;
  static const double compactButtonHeight = 44;
  static const double iconButtonSize = 44;
  static const double minTapTarget = 48;

  // B4 icon and bottom-nav indicator tokens
  static const double iconDefault = 24;
  static const double navIndicatorWidth = 56;
  static const double navIndicatorHeight = 28;

  /// 132px - max width of the toolbar sort control so the row stays single-line.
  static const double sortControlMaxWidth = 132;

  /// 72px - max width of the toolbar count pill so the title keeps priority.
  static const double countPillMaxWidth = 72;

  /// 380dp - screens narrower than this show the S03/S04 sort as an
  /// icon-only button so the toolbar title never truncates.
  static const double compactToolbarWidth = 380;

  // Tile sizes
  static const double thumbnailSize = 56; // saved row thumbnail (w-14 h-14)
  static const double detailThumbnailSize =
      48; // S04 saved row tile (w-12 h-12)
  static const double collectionTileSize = 40; // S01 collection icon tile

  // B3 form, settings and paywall sizes

  /// 28px - bottom padding inside scrolling form content.
  static const double formBottomPadding = 28;

  /// 52px - S06 Save to Library button and Save To Collection row.
  static const double tallFieldHeight = 52;

  /// 50px - S06 URL field.
  static const double urlFieldHeight = 50;

  /// 48px - standard form input / select row (S06, S07 search field).
  static const double inputHeight = 48;

  /// 40px - S07 result icon tile.
  static const double resultTileSize = 40;

  /// 36px - S09 settings row icon tile and S10 benefit tile.
  static const double smallIconTileSize = 36;

  /// 32px - S06 collection picker icon tile.
  static const double pickerIconTileSize = 32;

  /// 64px - S10 premium emblem.
  static const double emblemSize = 64;

  // B5 component geometry tokens (moved from widgets; values unchanged)
  static const double hairline = 1;
  static const double dividerThickness = 1;
  static const double focusBorderWidth = 1.5;
  static const double selectedBorderWidth = 2;
  static const double dragHandleWidth = 40;
  static const double dragHandleHeight = 4;
  static const double menuWidth = 224;
  static const double iconWellSize = 44;
  static const double compactFieldHeight = 44;
  static const double gridCardHeight = 88;
  static const double compactMinButtonWidth = 44;
  static const double compactMinButtonHeight = 40;
  static const double emptyStateIconSize = 56;
  static const double emptyStateMaxWidth = 260;
  static const double pickerRowMinHeight = 36;
  static const double proChipHeight = 32;
  static const double badgeSize = 30;
  static const double statIconSize = 28;
  static const double dotSize = 6;
  static const double renewalNoteMaxWidth = 320;
  static const double heroSubtitleMaxWidth = 300;
  static const double heroDotSize = 14;
  static const double heroDotOffset = 4;
  static const double planRadioSize = 20;
  static const double planRadioInnerSize = 10;
  static const double popularPillOffset = 10;
  static const double accordionMinHeight = 40;
  static const double searchActionSize = 44;
  static const double searchClearSize = 28;
  static const double searchDividerHeight = 16;
  static const double searchActionRadius = 22;
  static const double settingsValueMaxWidth = 110;
  static const double navInkRadius = 32;

  /// Switch tokens (MOCKUP.md 4.14).
  static const double switchWidth = 48;
  static const double switchHeight = 28;
  static const double switchThumbSize = 22;
}

/// Corner radii from MOCKUP.md section 3.4.
abstract final class AppRadii {
  // B4 shape language: larger, softer corners.
  static const double tiny = 4; // legacy tiny value (kept for callers)
  static const double xs = 6; // legacy small value (kept for callers)
  static const double sm = 12; // small tiles, chips, thumbnails
  static const double input = 16; // form inputs and search fields
  static const double md = 20; // cards, buttons, menus
  static const double lg = 24; // large cards and sheets content
  static const double sheet = 28; // bottom sheet top corners
  static const double pill = 999; // fully rounded pills

  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius inputRadius = BorderRadius.all(
    Radius.circular(input),
  );
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius largeCardRadius = BorderRadius.all(
    Radius.circular(lg),
  );
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
  static const BorderRadius tinyRadius = BorderRadius.all(
    Radius.circular(tiny),
  );
  static const BorderRadius xsRadius = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius sheetRadius = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );

  /// Wraps a radius value passed in by a caller.
  static BorderRadius all(double value) =>
      BorderRadius.all(Radius.circular(value));
}

/// Elevations / shadows from MOCKUP.md section 3.5.
abstract final class AppElevation {
  /// Shadow color for the anchored item action menu (exact `0x28000000`).
  static const Color menuShadow = Color(0x28000000);

  /// Two-layer soft shadow for cards and tiles (light theme).
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 4), blurRadius: 12),
  ];

  /// Two-layer shadow for bottom sheets and dialogs (light theme).
  static const List<BoxShadow> sheet = <BoxShadow>[
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, -1), blurRadius: 4),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, -6), blurRadius: 24),
  ];

  /// Two-layer shadow for anchored menus (light theme).
  static const List<BoxShadow> menu = <BoxShadow>[
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 8), blurRadius: 24),
  ];

  /// Two-layer shadow for floating controls (light theme).
  static const List<BoxShadow> floating = <BoxShadow>[
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 6), blurRadius: 16),
  ];

  /// Dark theme: no shadows; cards use a lighter surface tone instead.
  static const List<BoxShadow> cardDark = <BoxShadow>[];
  static const List<BoxShadow> sheetDark = <BoxShadow>[];
  static const List<BoxShadow> menuDark = <BoxShadow>[];
  static const List<BoxShadow> floatingDark = <BoxShadow>[];

  /// `0 1px 2px rgba(0,0,0,0.03)` - legacy search field shadow.
  static const List<BoxShadow> searchField = <BoxShadow>[
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  /// `0 -2px 8px rgba(0,0,0,0.03)` - legacy bottom navigation shadow.
  static const List<BoxShadow> bottomNav = <BoxShadow>[
    BoxShadow(color: Color(0x08000000), offset: Offset(0, -2), blurRadius: 8),
  ];
}

/// Hairline border used on inputs and dividers.
Border appBorder(Color color) => Border.all(color: color, width: 1);

/// Focus outline for inputs (1.5dp primary).
Border appFocusBorder(Color color) => Border.all(color: color, width: 1.5);

/// Shared card decoration: soft two-layer shadow in light, no shadow in dark.
BoxDecoration appCardDecoration(
  BuildContext context, {
  Color? color,
  BorderRadius radius = AppRadii.cardRadius,
  bool border = false,
}) {
  final AppColors c = context.colors;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: color ?? c.surface,
    borderRadius: radius,
    border: border ? appBorder(c.border) : null,
    boxShadow: dark ? AppElevation.cardDark : AppElevation.card,
  );
}

/// Shared sheet decoration: soft top shadow in light, none in dark.
BoxDecoration appSheetDecoration(BuildContext context) {
  final AppColors c = context.colors;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: c.surface,
    borderRadius: AppRadii.sheetRadius,
    boxShadow: dark ? AppElevation.sheetDark : AppElevation.sheet,
  );
}
