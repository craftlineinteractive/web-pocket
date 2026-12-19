import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Minimal loading state shared by database-backed screens (existing spinner).
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// Minimal neutral error state (INVENTED in C1; logged in docs/BUILD_LOG.md).
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          SharedStrings.loadError,
          textAlign: TextAlign.center,
          style: context.text.bodyMd.copyWith(color: c.textSecondary),
        ),
      ),
    );
  }
}
