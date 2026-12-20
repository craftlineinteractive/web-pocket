import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S10 hero: premium emblem with a small primary dot, title and subtitle.
class SubscriptionHero extends StatelessWidget {
  const SubscriptionHero({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: AppSpacing.emblemSize,
              height: AppSpacing.emblemSize,
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: AppRadii.largeCardRadius,
                border: Border.all(color: c.primary.withValues(alpha: 0.2)),
              ),
              child: Icon(
                AppIcons.workspacePremium,
                size: 30,
                color: c.primary,
              ),
            ),
            Positioned(
              top: -AppSpacing.heroDotOffset,
              right: -AppSpacing.heroDotOffset,
              child: Container(
                width: AppSpacing.heroDotSize,
                height: AppSpacing.heroDotSize,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: c.background,
                    width: AppSpacing.selectedBorderWidth,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          ProStrings.proHeroTitle,
          textAlign: TextAlign.center,
          style: context.text.heroTitle.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.heroSubtitleMaxWidth,
          ),
          child: Text(
            ProStrings.proHeroSubtitle,
            textAlign: TextAlign.center,
            style: context.text.bodyMd.copyWith(
              color: c.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

/// Small uppercase section caption used on S10.
class SubscriptionSectionHeader extends StatelessWidget {
  const SubscriptionSectionHeader({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xxs),
      child: Text(
        label,
        style: context.text.sectionCaptionSm.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}
