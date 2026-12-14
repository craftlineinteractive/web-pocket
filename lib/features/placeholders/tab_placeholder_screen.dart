import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Stand-in for a bottom-navigation tab that is not in this build batch.
///
/// Shows only the tab name, per the scope of this prompt.
class TabPlaceholderScreen extends StatelessWidget {
  const TabPlaceholderScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            style: context.text.headlineMd.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.comingSoon,
            style: context.text.bodyMd.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
