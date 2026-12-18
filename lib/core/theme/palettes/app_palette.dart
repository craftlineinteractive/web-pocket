import '../app_colors.dart';
import 'candidate_a_colors.dart';
import 'candidate_b_colors.dart';
import 'candidate_c_colors.dart';

/// Palette identifiers available to the app.
enum AppPaletteId { current, candidateA, candidateB, candidateC }

/// Single switch for the active palette.
///
/// [active] stays on the CURRENT olive/sand palette until the candidate is
/// chosen. The optional `APP_PALETTE` dart-define is only a preview harness
/// (`--dart-define=APP_PALETTE=candidate_a|b|c`); it never changes the
/// default and is not read at runtime in a release build.
abstract final class AppPalette {
  /// The one constant that selects the active palette.
  static const AppPaletteId active = AppPaletteId.current;

  static const String _preview = String.fromEnvironment('APP_PALETTE');

  static AppPaletteId get selected {
    switch (_preview) {
      case 'candidate_a':
        return AppPaletteId.candidateA;
      case 'candidate_b':
        return AppPaletteId.candidateB;
      case 'candidate_c':
        return AppPaletteId.candidateC;
      default:
        return active;
    }
  }

  static AppColors light([AppPaletteId? id]) =>
      _resolve(id ?? selected, dark: false);

  static AppColors dark([AppPaletteId? id]) =>
      _resolve(id ?? selected, dark: true);

  static AppColors _resolve(AppPaletteId id, {required bool dark}) {
    switch (id) {
      case AppPaletteId.current:
        return dark ? AppColors.dark : AppColors.light;
      case AppPaletteId.candidateA:
        return dark ? CandidateAColors.dark : CandidateAColors.light;
      case AppPaletteId.candidateB:
        return dark ? CandidateBColors.dark : CandidateBColors.light;
      case AppPaletteId.candidateC:
        return dark ? CandidateCColors.dark : CandidateCColors.light;
    }
  }
}
