import 'package:material_ui/material_ui.dart';

/// Final B5 color tokens (blue palette), for light and dark.
///
/// Widgets must read these through `context.colors` and never hardcode a hex
/// value. Dark surfaces are elevated grays, never pure black.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  /// Fully transparent color for Material surfaces and barriers.
  static const Color transparent = Color(0x00000000);

  const AppColors({
    required this.primary,
    required this.primaryHover,
    required this.onPrimary,
    required this.primaryContainer,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceLowest,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.border,
    required this.divider,
    required this.error,
    required this.success,
    required this.warning,
    required this.statusBarContent,
    required this.thumbnailPrimaryBg,
    required this.thumbnailPrimaryFg,
    required this.thumbnailNeutralBg,
    required this.thumbnailNeutralFg,
    required this.typeWebsiteBg,
    required this.typeWebsiteFg,
    required this.typeSocialBg,
    required this.typeSocialFg,
    required this.typeVideoBg,
    required this.typeVideoFg,
    required this.typeImageBg,
    required this.typeImageFg,
    required this.typeArticleBg,
    required this.typeArticleFg,
    required this.typeNoteBg,
    required this.typeNoteFg,
    required this.typeCustomBg,
    required this.typeCustomFg,
  });

  final Color primary;
  final Color primaryHover;
  final Color onPrimary;
  final Color primaryContainer;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceLowest;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color border;
  final Color divider;
  final Color error;
  final Color success;
  final Color warning;
  final Color statusBarContent;

  /// Thumbnail placeholder tints: primary pair and neutral pair.
  final Color thumbnailPrimaryBg;
  final Color thumbnailPrimaryFg;
  final Color thumbnailNeutralBg;
  final Color thumbnailNeutralFg;

  /// Per-type badge colors (7 item types, distinguishable in both themes).
  final Color typeWebsiteBg;
  final Color typeWebsiteFg;
  final Color typeSocialBg;
  final Color typeSocialFg;
  final Color typeVideoBg;
  final Color typeVideoFg;
  final Color typeImageBg;
  final Color typeImageFg;
  final Color typeArticleBg;
  final Color typeArticleFg;
  final Color typeNoteBg;
  final Color typeNoteFg;
  final Color typeCustomBg;
  final Color typeCustomFg;

  static const AppColors light = AppColors(
    primary: Color(0xFF0066CC),
    primaryHover: Color(0xFF0057B0),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE5F1FF),
    secondary: Color(0xFF5A5A66),
    background: Color(0xFFF7F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEFEEF4),
    surfaceLowest: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1C1C1E),
    textSecondary: Color(0xFF55555E),
    textTertiary: Color(0xFF6B6B75),
    border: Color(0xFFE0E0E6),
    divider: Color(0xFFEBEBF0),
    error: Color(0xFFD70015),
    success: Color(0xFF248A3D),
    warning: Color(0xFF8F5500),
    statusBarContent: Color(0xFF55555E),
    thumbnailPrimaryBg: Color(0xFFE5F1FF),
    thumbnailPrimaryFg: Color(0xFF0066CC),
    thumbnailNeutralBg: Color(0xFFEFEEF4),
    thumbnailNeutralFg: Color(0xFF5A5A66),
    typeWebsiteBg: Color(0xFFE3EEFF),
    typeWebsiteFg: Color(0xFF0B4A99),
    typeSocialBg: Color(0xFFD7F3EF),
    typeSocialFg: Color(0xFF0E5A52),
    typeVideoBg: Color(0xFFFDE7E7),
    typeVideoFg: Color(0xFF9B1C1C),
    typeImageBg: Color(0xFFFDECD9),
    typeImageFg: Color(0xFF8A4500),
    typeArticleBg: Color(0xFFEAE6FB),
    typeArticleFg: Color(0xFF4A2A9E),
    typeNoteBg: Color(0xFFFFF4D1),
    typeNoteFg: Color(0xFF6A4A00),
    typeCustomBg: Color(0xFFECECF1),
    typeCustomFg: Color(0xFF3B3B46),
  );

  static const AppColors dark = AppColors(
    primary: Color(0xFF6CB4FF),
    primaryHover: Color(0xFF85C2FF),
    onPrimary: Color(0xFF0B1C33),
    primaryContainer: Color(0xFF173A5E),
    secondary: Color(0xFFB0B0BC),
    background: Color(0xFF0E0E10),
    surface: Color(0xFF17171A),
    surfaceAlt: Color(0xFF222226),
    surfaceLowest: Color(0xFF09090B),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFB4B4BC),
    textTertiary: Color(0xFF8A8A93),
    border: Color(0xFF303036),
    divider: Color(0xFF28282E),
    error: Color(0xFFFF6961),
    success: Color(0xFF6FD08C),
    warning: Color(0xFFF0C36A),
    statusBarContent: Color(0xFFF5F5F7),
    thumbnailPrimaryBg: Color(0xFF173A5E),
    thumbnailPrimaryFg: Color(0xFF6CB4FF),
    thumbnailNeutralBg: Color(0xFF222226),
    thumbnailNeutralFg: Color(0xFFB0B0BC),
    typeWebsiteBg: Color(0xFF1F335A),
    typeWebsiteFg: Color(0xFFBDD9FF),
    typeSocialBg: Color(0xFF1B3836),
    typeSocialFg: Color(0xFF9BE0D6),
    typeVideoBg: Color(0xFF4A2426),
    typeVideoFg: Color(0xFFFFB3AE),
    typeImageBg: Color(0xFF472D1B),
    typeImageFg: Color(0xFFFFC797),
    typeArticleBg: Color(0xFF30264F),
    typeArticleFg: Color(0xFFD2C2FF),
    typeNoteBg: Color(0xFF443817),
    typeNoteFg: Color(0xFFF4D27E),
    typeCustomBg: Color(0xFF2A2A31),
    typeCustomFg: Color(0xFFC6C6D2),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? primaryHover,
    Color? onPrimary,
    Color? primaryContainer,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceLowest,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? border,
    Color? divider,
    Color? error,
    Color? success,
    Color? warning,
    Color? statusBarContent,
    Color? thumbnailPrimaryBg,
    Color? thumbnailPrimaryFg,
    Color? thumbnailNeutralBg,
    Color? thumbnailNeutralFg,
    Color? typeWebsiteBg,
    Color? typeWebsiteFg,
    Color? typeSocialBg,
    Color? typeSocialFg,
    Color? typeVideoBg,
    Color? typeVideoFg,
    Color? typeImageBg,
    Color? typeImageFg,
    Color? typeArticleBg,
    Color? typeArticleFg,
    Color? typeNoteBg,
    Color? typeNoteFg,
    Color? typeCustomBg,
    Color? typeCustomFg,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceLowest: surfaceLowest ?? this.surfaceLowest,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      statusBarContent: statusBarContent ?? this.statusBarContent,
      thumbnailPrimaryBg: thumbnailPrimaryBg ?? this.thumbnailPrimaryBg,
      thumbnailPrimaryFg: thumbnailPrimaryFg ?? this.thumbnailPrimaryFg,
      thumbnailNeutralBg: thumbnailNeutralBg ?? this.thumbnailNeutralBg,
      thumbnailNeutralFg: thumbnailNeutralFg ?? this.thumbnailNeutralFg,
      typeWebsiteBg: typeWebsiteBg ?? this.typeWebsiteBg,
      typeWebsiteFg: typeWebsiteFg ?? this.typeWebsiteFg,
      typeSocialBg: typeSocialBg ?? this.typeSocialBg,
      typeSocialFg: typeSocialFg ?? this.typeSocialFg,
      typeVideoBg: typeVideoBg ?? this.typeVideoBg,
      typeVideoFg: typeVideoFg ?? this.typeVideoFg,
      typeImageBg: typeImageBg ?? this.typeImageBg,
      typeImageFg: typeImageFg ?? this.typeImageFg,
      typeArticleBg: typeArticleBg ?? this.typeArticleBg,
      typeArticleFg: typeArticleFg ?? this.typeArticleFg,
      typeNoteBg: typeNoteBg ?? this.typeNoteBg,
      typeNoteFg: typeNoteFg ?? this.typeNoteFg,
      typeCustomBg: typeCustomBg ?? this.typeCustomBg,
      typeCustomFg: typeCustomFg ?? this.typeCustomFg,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: c(primary, other.primary),
      primaryHover: c(primaryHover, other.primaryHover),
      onPrimary: c(onPrimary, other.onPrimary),
      primaryContainer: c(primaryContainer, other.primaryContainer),
      secondary: c(secondary, other.secondary),
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceAlt: c(surfaceAlt, other.surfaceAlt),
      surfaceLowest: c(surfaceLowest, other.surfaceLowest),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textTertiary: c(textTertiary, other.textTertiary),
      border: c(border, other.border),
      divider: c(divider, other.divider),
      error: c(error, other.error),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      statusBarContent: c(statusBarContent, other.statusBarContent),
      thumbnailPrimaryBg: c(thumbnailPrimaryBg, other.thumbnailPrimaryBg),
      thumbnailPrimaryFg: c(thumbnailPrimaryFg, other.thumbnailPrimaryFg),
      thumbnailNeutralBg: c(thumbnailNeutralBg, other.thumbnailNeutralBg),
      thumbnailNeutralFg: c(thumbnailNeutralFg, other.thumbnailNeutralFg),
      typeWebsiteBg: c(typeWebsiteBg, other.typeWebsiteBg),
      typeWebsiteFg: c(typeWebsiteFg, other.typeWebsiteFg),
      typeSocialBg: c(typeSocialBg, other.typeSocialBg),
      typeSocialFg: c(typeSocialFg, other.typeSocialFg),
      typeVideoBg: c(typeVideoBg, other.typeVideoBg),
      typeVideoFg: c(typeVideoFg, other.typeVideoFg),
      typeImageBg: c(typeImageBg, other.typeImageBg),
      typeImageFg: c(typeImageFg, other.typeImageFg),
      typeArticleBg: c(typeArticleBg, other.typeArticleBg),
      typeArticleFg: c(typeArticleFg, other.typeArticleFg),
      typeNoteBg: c(typeNoteBg, other.typeNoteBg),
      typeNoteFg: c(typeNoteFg, other.typeNoteFg),
      typeCustomBg: c(typeCustomBg, other.typeCustomBg),
      typeCustomFg: c(typeCustomFg, other.typeCustomFg),
    );
  }
}

/// `context.colors` shorthand for the active [AppColors].
extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
