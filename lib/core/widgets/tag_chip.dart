import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Read-only or removable tag chip (MOCKUP.md 4.9) used in S05 and S06.
class TagChip extends StatelessWidget {
  const TagChip({
    required this.label,
    this.onRemove,
    super.key,
  });

  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadii.xsRadius,
        border: appBorder(c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '#$label',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.badge.copyWith(color: c.textPrimary),
          ),
          if (onRemove != null) ...<Widget>[
            const SizedBox(width: AppSpacing.xxs),
            GestureDetector(
              onTap: onRemove,
              child: Icon(AppIcons.close, size: 14, color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
