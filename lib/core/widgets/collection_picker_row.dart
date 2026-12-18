import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Compact collection selector pill/row (MOCKUP.md 4.18), showing the current
/// collection name and an `unfold_more` affordance.
class CollectionPickerRow extends StatelessWidget {
  const CollectionPickerRow({
    required this.label,
    this.onTap,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: c.surfaceAlt,
        borderRadius: AppRadii.chipRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.chipRadius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x10,
              vertical: AppSpacing.x6,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadii.chipRadius,
              border: appBorder(c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelSm.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.x6),
                Icon(AppIcons.unfoldMore, size: 16, color: c.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
