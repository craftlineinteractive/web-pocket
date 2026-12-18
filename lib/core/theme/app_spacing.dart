import 'package:material_ui/material_ui.dart';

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

  // Control heights
  static const double searchFieldHeight = 46;
  static const double chipHeight = 32;
  static const double primaryButtonHeight = 48;
  static const double compactButtonHeight = 44;
  static const double iconButtonSize = 44;
  static const double minTapTarget = 48;

  // Tile sizes
  static const double thumbnailSize = 56; // saved row thumbnail (w-14 h-14)
  static const double detailThumbnailSize = 48; // S04 saved row tile (w-12 h-12)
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

  /// Switch tokens (MOCKUP.md 4.14).
  static const double switchWidth = 48;
  static const double switchHeight = 28;
  static const double switchThumbSize = 22;
}

/// Corner radii from MOCKUP.md section 3.4.
abstract final class AppRadii {
  // Exact leftover values (B4 tokenization; numbers unchanged)
  static const double tiny = 4; // type badges and small labels
  static const double xs = 6; // tag chips, toggle segment
  static const double sheet = 28; // bottom sheet and dialog corners

  static const double sm = 8; // chips, small icon tiles (`rounded-lg`)
  static const double md = 12; // cards, search field, buttons (`rounded-xl`)
  static const double lg = 16; // large cards (`rounded-2xl`)
  static const double pill = 999; // fully rounded pills

  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius largeCardRadius =
      BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillRadius =
      BorderRadius.all(Radius.circular(pill));
  static const BorderRadius tinyRadius =
      BorderRadius.all(Radius.circular(tiny));
  static const BorderRadius xsRadius = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius sheetRadius =
      BorderRadius.vertical(top: Radius.circular(sheet));

  /// Wraps a radius value passed in by a caller.
  static BorderRadius all(double value) =>
      BorderRadius.all(Radius.circular(value));
}

/// Elevations / shadows from MOCKUP.md section 3.5.
abstract final class AppElevation {
  /// Shadow color for the anchored item action menu (exact `0x28000000`).
  static const Color menuShadow = Color(0x28000000);

  /// `0 1px 3px rgba(0,0,0,0.02)` - saved item rows on S01/S02.
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: Color(0x05000000), offset: Offset(0, 1), blurRadius: 3),
  ];

  /// `0 1px 2px rgba(0,0,0,0.03)` - search field.
  static const List<BoxShadow> searchField = <BoxShadow>[
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  /// `0 -2px 8px rgba(0,0,0,0.03)` - bottom navigation.
  static const List<BoxShadow> bottomNav = <BoxShadow>[
    BoxShadow(color: Color(0x08000000), offset: Offset(0, -2), blurRadius: 8),
  ];
}

/// Hairline border used on every card and input.
Border appBorder(Color color) => Border.all(color: color, width: 1);
