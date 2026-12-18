import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S10 Pro benefit row: 36px `primaryContainer` icon tile, 14/600 title and
/// 12px description.
class BenefitRow extends StatelessWidget {
  const BenefitRow({
    required this.icon,
    required this.title,
    required this.description,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: AppSpacing.smallIconTileSize,
          height: AppSpacing.smallIconTileSize,
          decoration: BoxDecoration(
            color: c.primaryContainer,
            borderRadius: AppRadii.cardRadius,
          ),
          child: Icon(icon, size: 20, color: c.primary),
        ),
        const SizedBox(width: AppSpacing.x14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.resultTitle.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySm.copyWith(
                  color: c.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
