import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';

/// The "Save New Content" card on S01.
///
/// Surface card, 16px radius, 16px padding, a full-width 48px primary button
/// and a centered 12px helper line (MOCKUP.md section 6, S01).
class HomeSaveCard extends StatelessWidget {
  const HomeSaveCard({this.onSaveTap, super.key});

  final VoidCallback? onSaveTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.largeCardRadius,
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: <Widget>[
          PrimaryButton(
            label: AppStrings.homeSaveButton,
            icon: AppIcons.addCircle,
            onPressed: onSaveTap,
          ),
          const SizedBox(height: 10),
          Text(
            AppStrings.homeSaveHelper,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySm.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
