import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// INVENTED (C4): label/value row used by the S09 import result and storage
/// sheets. Optional [subtitle] shows a smaller detail line under the label.
class SettingsStatRow extends StatelessWidget {
  const SettingsStatRow({
    required this.label,
    required this.value,
    this.subtitle,
    super.key,
  });

  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: context.text.bodyMd.copyWith(color: c.textSecondary),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    subtitle!,
                    style: context.text.bodySm.copyWith(
                      color: c.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelMediumStrong.copyWith(
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
