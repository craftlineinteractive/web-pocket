import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../data/backup/backup_models.dart';
import 'settings_stat_row.dart';

/// INVENTED (C4): result sheet shown after a backup import.
class ImportResultSheet extends StatelessWidget {
  const ImportResultSheet({required this.summary, super.key});

  final BackupImportSummary summary;

  static Future<void> show(BuildContext context, BackupImportSummary summary) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ImportResultSheet(summary: summary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: SettingsStrings.settingsBackupImportTitle,
      subtitle: SettingsStrings.settingsBackupImportSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SettingsStatRow(
            label: SettingsStrings.settingsBackupImportAdded,
            value: '${summary.added}',
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsBackupImportDuplicates,
            value: '${summary.skippedDuplicates}',
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsBackupImportInvalid,
            value: '${summary.skippedInvalid}',
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsBackupImportCollections,
            value: '${summary.collectionsCreated}',
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsBackupImportTags,
            value: '${summary.tagsCreated}',
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: SettingsStrings.settingsBackupImportDone,
            icon: AppIcons.check,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
