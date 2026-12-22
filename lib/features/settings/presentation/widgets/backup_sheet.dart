import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import 'settings_action_row.dart';

/// Actions offered by the S09 Backup & Restore sheet.
enum BackupAction { export, import }

/// INVENTED (C4): Backup & Restore sheet with Export Backup and Import Backup.
class BackupSheet extends StatelessWidget {
  const BackupSheet({super.key});

  static Future<BackupAction?> show(BuildContext context) {
    return showModalBottomSheet<BackupAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const BackupSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return AppBottomSheet(
      title: SettingsStrings.settingsBackup,
      subtitle: SettingsStrings.settingsBackupSheetSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SettingsActionRow(
            icon: AppIcons.driveFileMove,
            label: SettingsStrings.settingsBackupExportAction,
            onTap: () => Navigator.of(context).pop(BackupAction.export),
          ),
          SettingsActionRow(
            icon: AppIcons.download,
            label: SettingsStrings.settingsBackupImportAction,
            onTap: () => Navigator.of(context).pop(BackupAction.import),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            SettingsStrings.settingsBackupNote,
            style: context.text.bodySm.copyWith(color: c.textTertiary),
          ),
          const SizedBox(height: AppSpacing.x6),
          Text(
            SettingsStrings.settingsBackupFileNotice,
            style: context.text.bodySm.copyWith(color: c.textTertiary),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
