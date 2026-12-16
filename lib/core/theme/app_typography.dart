import 'package:material_ui/material_ui.dart';

/// Typography from MOCKUP.md section 3.2.
///
/// Sizes, line heights and letter spacings are the exact values in the Stitch
/// HTML. The family is Inter, bundled in `assets/fonts/` (no google_fonts, the
/// app must work offline).
///
/// Styles are exposed as instance getters so widgets can read them through
/// `context.text`, and AppTheme can use a single `const AppTypography()`.
@immutable
class AppTypography {
  const AppTypography();

  static const String fontFamily = 'Inter';

  // --- Named scale that exists verbatim in save_new_content HTML ---
  TextStyle get displayLg => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      );

  TextStyle get headlineLg => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 26,
        height: 34 / 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      );

  TextStyle get headlineMd => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      );

  TextStyle get headlineSm => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
      );

  TextStyle get bodyLg => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
      );

  TextStyle get bodyMd => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
      );

  TextStyle get bodySm => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
      );

  TextStyle get labelLg => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      );

  TextStyle get labelSm => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      );

  // --- Role styles actually used by the mockup screens ---

  /// 26px / 600 - S01 "Your Library", S02 "Saved".
  TextStyle get screenTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 26,
        height: 1.15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      );

  /// 12px / 400 - subtitle under a screen title.
  TextStyle get screenSubtitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
      );

  /// 16px / 600 - "Recently Saved", "My Collections", "All Saved".
  TextStyle get sectionTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w600,
      );

  /// 14px / 500 - saved item title.
  TextStyle get itemTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w500,
      );

  /// 14px / 600 - collection name in a card.
  TextStyle get collectionTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w600,
      );

  /// 11px / 400 - "Saved 2 hours ago".
  TextStyle get meta => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 11,
        height: 1.25,
        fontWeight: FontWeight.w400,
      );

  /// 11px / 500 - type badge label inside a row.
  TextStyle get badge => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w500,
      );

  /// 12px / 500 - filter chip label.
  TextStyle get chip => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w500,
      );

  /// 12px / 600 - "Go Pro" pill.
  TextStyle get proChip => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w600,
      );

  /// 14px / 500 - primary button label.
  TextStyle get button => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w500,
      );

  /// 12px / 500 - "See All" text button.
  TextStyle get textButton => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w500,
      );

  /// 11px / 400 - bottom navigation label.
  TextStyle get navLabel => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w400,
      );

  /// 14px / 400 - search field hint.
  TextStyle get searchHint => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w400,
      );

  /// 10px / 600 - overline badge on a preview image (S05).
  TextStyle get overlineBadge => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 10,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      );

  /// 20px / 700 - back-header screen title (S04).
  TextStyle get backHeaderTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      );

  /// 18px / 700 - S08 sheet title and S05 hero content title.
  TextStyle get detailHeadline => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        height: 1.25,
        fontWeight: FontWeight.w700,
      );

  /// 13px / 600 - form field label (S08 Create Collection).
  TextStyle get fieldLabel => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 1.25,
        fontWeight: FontWeight.w600,
      );

  /// 11px / 600 - uppercase stat or section captions (S03, S05, ItemActionMenu).
  TextStyle get uppercaseLabel => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      );

  /// 26px / 700 - S09 "Settings" title.
  TextStyle get screenTitleBold => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 26,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );

  /// 13px / 400 - S09 header subtitle and form helper copy.
  TextStyle get screenSubtitleLarge => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w400,
      );

  /// 13px / 400 - form helper text and descriptions.
  TextStyle get bodyCompact => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 1.45,
        fontWeight: FontWeight.w400,
      );

  /// 17px / 700 - S06 "Add a Link" card heading.
  TextStyle get cardHeading => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        height: 1.2,
        fontWeight: FontWeight.w700,
      );

  /// 13px / 500 - form row labels and collection picker names.
  TextStyle get labelMediumStrong => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w500,
      );

  /// 14px / 600 - S07 search result title.
  TextStyle get resultTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w600,
      );

  /// 24px / 700 - S10 paywall hero title.
  TextStyle get heroTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );

  /// 16px / 700 - S10 plan title and price.
  TextStyle get planTitle => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        height: 1.25,
        fontWeight: FontWeight.w700,
      );

  /// 16px / 600 - S10 Continue button label.
  TextStyle get buttonLarge => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        height: 1.2,
        fontWeight: FontWeight.w600,
      );

  /// 13px / 600 - S09 soft Go Pro chip label.
  TextStyle get proChipLarge => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w600,
      );

  /// 13px / 600 with tracking - S09 section captions (`tracking-wide`).
  TextStyle get sectionCaption => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      );

  /// 15px / 500 - S07 editable search input text.
  TextStyle get searchInput => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        height: 1.3,
        fontWeight: FontWeight.w500,
      );

  /// 12px / 600 with tracking - S10 section captions (`tracking-wider`).
  TextStyle get sectionCaptionSm => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      );
}

/// `context.text` shorthand for the typography tokens.
extension AppTypographyContext on BuildContext {
  AppTypography get text => const AppTypography();
}
