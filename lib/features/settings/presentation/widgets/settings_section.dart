import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S09 grouped settings card: uppercase caption, 16px-radius `surface` card
/// with 1px border and hairline dividers between rows.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xxs,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            title,
            style: context.text.sectionCaption.copyWith(color: c.textTertiary),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: appCardDecoration(
            context,
            radius: AppRadii.largeCardRadius,
          ),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < children.length; i++) ...<Widget>[
                if (i > 0)
                  Divider(
                    height: AppSpacing.hairline,
                    thickness: AppSpacing.dividerThickness,
                    color: c.divider,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
