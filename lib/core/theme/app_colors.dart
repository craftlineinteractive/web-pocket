import 'package:material_ui/material_ui.dart';

/// Every color token from MOCKUP.md section 3.1, for light and dark.
///
/// Widgets must read these through `context.colors` and never hardcode a hex
/// value. Values are exact Tailwind tokens lifted from the Stitch HTML.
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
    required this.thumbnailOliveBg,
    required this.thumbnailOliveFg,
    required this.thumbnailSandBg,
    required this.thumbnailSandFg,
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

  /// Thumbnail placeholder tints, per MOCKUP.md 3.1 (olive + sand pairs).
  final Color thumbnailOliveBg;
  final Color thumbnailOliveFg;
  final Color thumbnailSandBg;
  final Color thumbnailSandFg;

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
    primary: Color(0xFF687747),
    primaryHover: Color(0xFF5B693E),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE8ECD9),
    secondary: Color(0xFF9A7659),
    background: Color(0xFFF7F6F0),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF0EFE7),
    surfaceLowest: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF292B24),
    textSecondary: Color(0xFF74766C),
    textTertiary: Color(0xFF9B9C91),
    border: Color(0xFFE5E4DA),
    divider: Color(0xFFEAE9E1),
    error: Color(0xFFC65D55),
    success: Color(0xFF39845A),
    warning: Color(0xFFB9853F),
    statusBarContent: Color(0xFF74766C),
    thumbnailOliveBg: Color(0xFFE8ECD9),
    thumbnailOliveFg: Color(0xFF687747),
    thumbnailSandBg: Color(0xFFF0EFE7),
    thumbnailSandFg: Color(0xFF9A7659),
    typeWebsiteBg: Color(0xFFE8ECD9),
    typeWebsiteFg: Color(0xFF4F5B33),
    typeSocialBg: Color(0xFFDCE9E4),
    typeSocialFg: Color(0xFF245548),
    typeVideoBg: Color(0xFFF0EFE7),
    typeVideoFg: Color(0xFF7A5636),
    typeImageBg: Color(0xFFF3E6D6),
    typeImageFg: Color(0xFF7A4A1F),
    typeArticleBg: Color(0xFFEFEDE2),
    typeArticleFg: Color(0xFF5F4A32),
    typeNoteBg: Color(0xFFE6EAD8),
    typeNoteFg: Color(0xFF44522A),
    typeCustomBg: Color(0xFFECEBE3),
    typeCustomFg: Color(0xFF4C4E44),
  );

  static const AppColors dark = AppColors(
    primary: Color(0xFFB7C38C),
    primaryHover: Color(0xFFA6B27D),
    onPrimary: Color(0xFF171914),
    primaryContainer: Color(0xFF3B442D),
    secondary: Color(0xFFD0A987),
    background: Color(0xFF171914),
    surface: Color(0xFF20231D),
    surfaceAlt: Color(0xFF292D24),
    surfaceLowest: Color(0xFF12140F),
    textPrimary: Color(0xFFF1F0E8),
    textSecondary: Color(0xFFB8B9AA),
    textTertiary: Color(0xFF898D7D),
    border: Color(0xFF414638),
    divider: Color(0xFF34382D),
    error: Color(0xFFE77B71),
    success: Color(0xFF75BC8A),
    warning: Color(0xFFE1B66E),
    statusBarContent: Color(0xFFF1F0E8),
    thumbnailOliveBg: Color(0xFF3B442D),
    thumbnailOliveFg: Color(0xFFB7C38C),
    thumbnailSandBg: Color(0xFF292D24),
    thumbnailSandFg: Color(0xFFD0A987),
    typeWebsiteBg: Color(0xFF3B442D),
    typeWebsiteFg: Color(0xFFC7D29E),
    typeSocialBg: Color(0xFF243D35),
    typeSocialFg: Color(0xFF8FCDB6),
    typeVideoBg: Color(0xFF3B3A2E),
    typeVideoFg: Color(0xFFE0B283),
    typeImageBg: Color(0xFF4A3A28),
    typeImageFg: Color(0xFFF0C090),
    typeArticleBg: Color(0xFF3B3829),
    typeArticleFg: Color(0xFFD6B48F),
    typeNoteBg: Color(0xFF38422A),
    typeNoteFg: Color(0xFFC0D08F),
    typeCustomBg: Color(0xFF343830),
    typeCustomFg: Color(0xFFB8BCAA),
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
    Color? thumbnailOliveBg,
    Color? thumbnailOliveFg,
    Color? thumbnailSandBg,
    Color? thumbnailSandFg,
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
      thumbnailOliveBg: thumbnailOliveBg ?? this.thumbnailOliveBg,
      thumbnailOliveFg: thumbnailOliveFg ?? this.thumbnailOliveFg,
      thumbnailSandBg: thumbnailSandBg ?? this.thumbnailSandBg,
      thumbnailSandFg: thumbnailSandFg ?? this.thumbnailSandFg,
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
      thumbnailOliveBg: c(thumbnailOliveBg, other.thumbnailOliveBg),
      thumbnailOliveFg: c(thumbnailOliveFg, other.thumbnailOliveFg),
      thumbnailSandBg: c(thumbnailSandBg, other.thumbnailSandBg),
      thumbnailSandFg: c(thumbnailSandFg, other.thumbnailSandFg),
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
