import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S10 plan option card (Yearly / Monthly) with a visual radio circle, price
/// and optional "POPULAR" pill. Selection is visual state only.
class PlanOptionCard extends StatelessWidget {
  const PlanOptionCard({
    required this.title,
    required this.period,
    required this.billed,
    required this.price,
    required this.selected,
    required this.onTap,
    this.popular = false,
    super.key,
  });

  final String title;
  final String period;
  final String billed;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final bool popular;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final BorderRadius radius = AppRadii.largeCardRadius;

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            decoration: appCardDecoration(context, radius: radius).copyWith(
              border: selected ? Border.all(color: c.primary, width: 2) : null,
            ),
            child: Material(
              color: AppColors.transparent,
              borderRadius: radius,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? c.primary : c.border,
                            width: 2,
                          ),
                        ),
                        child: selected
                            ? Center(
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: c.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.planTitle.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: Text(
                                    '${AppStrings.proBullet} $period',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.labelSm.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              billed,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySm.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            price,
                            maxLines: 1,
                            style: context.text.planTitle.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.proGooglePlay,
                            maxLines: 1,
                            style: context.text.meta.copyWith(
                              color: c.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (popular)
            Positioned(
              top: -10,
              right: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x10,
                  vertical: AppSpacing.x2,
                ),
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Text(
                  AppStrings.proPopular,
                  maxLines: 1,
                  style: context.text.overlineBadge.copyWith(
                    color: c.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
