import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// INVENTED (C2): minimal confirmation dialog built from tokens.
///
/// Not designed in the mockups (MOCKUP.md 4.19). Used for item delete,
/// collection delete, discard changes and the duplicate-save warning.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.destructive = true,
    this.cancelLabel = SharedStrings.cancelLabel,
    super.key,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  /// Returns true when the user confirms; false on cancel or dismiss.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = true,
    String cancelLabel = SharedStrings.cancelLabel,
  }) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: AppColors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.largeCardRadius,
      ),
      title: Text(
        title,
        style: context.text.sectionTitle.copyWith(color: c.textPrimary),
      ),
      content: Text(
        message,
        style: context.text.bodyMd.copyWith(color: c.textSecondary),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSpacing.minTapTarget),
          ),
          child: Text(
            cancelLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.button.copyWith(color: c.textSecondary),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: destructive ? c.error : c.primary,
            foregroundColor: destructive ? c.surface : c.onPrimary,
            minimumSize: const Size(0, AppSpacing.minTapTarget),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            shape: const StadiumBorder(),
            textStyle: context.text.button,
          ),
          child: Text(
            confirmLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.button.copyWith(
              color: destructive ? c.surface : c.onPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
