import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S10 legal footer: "Terms of Service • Privacy Policy".
class SubscriptionLegalFooter extends StatelessWidget {
  const SubscriptionLegalFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        _LegalLink(
          label: AppStrings.proTerms,
          // TODO(logic): open the Terms of Service page.
          onTap: () {},
        ),
        Text(
          AppStrings.proBullet,
          style: context.text.bodySm.copyWith(color: c.textTertiary),
        ),
        _LegalLink(
          label: AppStrings.proPrivacy,
          // TODO(logic): open the Privacy Policy page.
          onTap: () {},
        ),
      ],
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(
          AppSpacing.compactMinButtonWidth,
          AppSpacing.compactMinButtonHeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        foregroundColor: c.textSecondary,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.text.bodySm.copyWith(
          color: c.textSecondary,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
