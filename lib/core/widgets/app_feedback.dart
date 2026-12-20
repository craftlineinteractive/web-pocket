import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// INVENTED (C2): single SnackBar helper using theme tokens.
///
/// Screens and sheets call this instead of building SnackBars themselves.
abstract final class AppFeedback {
  static SnackBar build(BuildContext context, String message) {
    final AppColors c = context.colors;
    return SnackBar(
      content: Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySm.copyWith(color: c.surface),
      ),
      backgroundColor: c.textPrimary,
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
      margin: const EdgeInsets.all(AppSpacing.md),
      duration: const Duration(seconds: 2),
    );
  }

  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(build(context, message));
  }

  /// Shows [message] through a previously captured messenger (used after a
  /// sheet or page pops, when its own context is no longer valid).
  static void showOn(
    ScaffoldMessengerState messenger,
    BuildContext context,
    String message,
  ) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(build(context, message));
  }
}
