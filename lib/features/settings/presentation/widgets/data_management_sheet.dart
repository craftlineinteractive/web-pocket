import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import 'settings_action_row.dart';

/// INVENTED (C4): Data Management sheet. Tapping Delete All Data resolves
/// with `true`; the caller asks for confirmation and runs the delete.
class DataManagementSheet extends StatelessWidget {
  const DataManagementSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const DataManagementSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return AppBottomSheet(
      title: SettingsStrings.settingsDataManagement,
      subtitle: SettingsStrings.settingsDataManagementSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            SettingsStrings.settingsDataManagementNote,
            style: context.text.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          SettingsActionRow(
            icon: AppIcons.deleteOutline,
            label: SettingsStrings.settingsDataManagementDeleteAction,
            destructive: true,
            onTap: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
