import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../app/providers/backup_providers.dart';
import '../../../app/providers/repository_providers.dart';
import '../../../app/providers/settings_providers.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/backup_file_name.dart';
import '../../../core/utils/format_bytes.dart';
import '../../../core/utils/settings_labels.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../core/widgets/sort_options_sheet.dart';
import '../../../data/backup/backup_models.dart';
import '../../../data/backup/backup_validation.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/repositories/storage_repository.dart';
import 'widgets/backup_sheet.dart';
import 'widgets/data_management_sheet.dart';
import 'widgets/import_result_sheet.dart';
import 'widgets/settings_section.dart';
import 'widgets/settings_tile.dart';
import 'widgets/storage_sheet.dart';

part 'settings_actions.dart';

/// S09 - Settings.
///
/// Live rows: Theme (persisted, system/light/dark), Backup & Restore, Import
/// Content, Export Content, Storage Management, Clear Cache, Data Management,
/// plus the version row and footer read from the platform. The notifications
/// switch is visual only (stub, C6) and the App Appearance row stays a no-op
/// because its options are not designed.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({this.tabIndex, super.key});

  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _busy = false;

  void _setBusy(bool value) {
    if (mounted) setState(() => _busy = value);
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final AppSettings settings = ref.watch(settingsControllerProvider);
    final AsyncValue<StorageSnapshot> storageAsync = ref.watch(
      storageSnapshotProvider,
    );
    final StorageSnapshot? storage = storageAsync.asData?.value;
    final String? storageValue = storage == null
        ? (storageAsync.isLoading ? null : SettingsStrings.settingsStorageNone)
        : formatBytes(storage.databaseBytes);
    final String? cacheValue = storage == null
        ? (storageAsync.isLoading ? null : SettingsStrings.settingsStorageNone)
        : formatBytes(storage.cacheBytes);
    final AppVersion? appVersion = ref.watch(appVersionProvider).asData?.value;
    final String? versionLabel = appVersion == null
        ? null
        : SettingsStrings.settingsVersion(appVersion.version);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.xs,
          AppSpacing.screenPadding,
          AppSpacing.bottomNavClearance,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ScreenHeader(
              title: SharedStrings.navSettings,
              subtitle: SettingsStrings.settingsSubtitle,
              boldTitle: true,
              largeSubtitle: true,
              softProChip: true,
              onProTap: () => AppNavigator.openSubscription(context),
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: SettingsStrings.settingsSectionAppearance,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.palette,
                  title: SettingsStrings.settingsTheme,
                  subtitle: SettingsStrings.settingsThemeSubtitle,
                  value: themeSettingLabel(settings.themeMode),
                  valueEmphasis: true,
                  onTap: _pickTheme,
                ),
                SettingsTile(
                  icon: AppIcons.tune,
                  title: SettingsStrings.settingsAppAppearance,
                  subtitle: SettingsStrings.settingsAppAppearanceSubtitle,
                  // TODO(logic): App Appearance has no designed options
                  // (NEEDS DECISION); kept as a no-op.
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: SettingsStrings.settingsSectionDataStorage,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.cloudUpload,
                  title: SettingsStrings.settingsBackup,
                  subtitle: SettingsStrings.settingsBackupSubtitle,
                  onTap: _busy ? null : _openBackupSheet,
                ),
                SettingsTile(
                  icon: AppIcons.download,
                  title: SettingsStrings.settingsImport,
                  subtitle: SettingsStrings.settingsImportSubtitle,
                  onTap: _busy ? null : _importBackup,
                ),
                SettingsTile(
                  icon: AppIcons.driveFileMove,
                  title: SettingsStrings.settingsExport,
                  subtitle: SettingsStrings.settingsExportSubtitle,
                  onTap: _busy ? null : _exportBackup,
                ),
                SettingsTile(
                  icon: AppIcons.hardDrive,
                  title: SettingsStrings.settingsStorage,
                  subtitle: SettingsStrings.settingsStorageSubtitle,
                  value: storageValue,
                  compactValue: true,
                  onTap: _busy ? null : _openStorage,
                ),
                SettingsTile(
                  icon: AppIcons.clearCache,
                  title: SettingsStrings.settingsClearCache,
                  subtitle: SettingsStrings.settingsClearCacheSubtitle,
                  value: cacheValue,
                  compactValue: true,
                  onTap: _busy ? null : _clearCache,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: SettingsStrings.settingsSectionPrivacy,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.shield,
                  title: SettingsStrings.settingsPrivacy,
                  subtitle: SettingsStrings.settingsPrivacySubtitle,
                  // TODO(logic): open privacy sheet (wired in the next commit).
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.verifiedUser,
                  title: SettingsStrings.settingsPermissions,
                  subtitle: SettingsStrings.settingsPermissionsSubtitle,
                  // TODO(logic): open permissions sheet (wired next commit).
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.database,
                  title: SettingsStrings.settingsDataManagement,
                  subtitle: SettingsStrings.settingsDataManagementSubtitle,
                  onTap: _busy ? null : _openDataManagement,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: SettingsStrings.settingsSectionNotifications,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.notifications,
                  title: SettingsStrings.settingsNotificationsRow,
                  subtitle: SettingsStrings.settingsNotificationsSubtitle,
                  trailing: AppSwitch(
                    value: _notificationsEnabled,
                    semanticsLabel: SettingsStrings.settingsNotificationsRow,
                    // TODO(C6): notifications feature; switch is visual only.
                    onChanged: (bool value) =>
                        setState(() => _notificationsEnabled = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: SettingsStrings.settingsSectionSupport,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.supportAgent,
                  title: SettingsStrings.settingsHelp,
                  subtitle: SettingsStrings.settingsHelpSubtitle,
                  // TODO(logic): open help sheet (wired in the next commit).
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.feedback,
                  title: SettingsStrings.settingsFeedback,
                  subtitle: SettingsStrings.settingsFeedbackSubtitle,
                  // TODO(logic): open feedback sheet (wired in the next
                  // commit).
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.star,
                  title: SettingsStrings.settingsRate,
                  subtitle: SettingsStrings.settingsRateSubtitle,
                  // TODO(logic): open store listing (wired in the next
                  // commit).
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.info,
                  title: SettingsStrings.settingsAbout,
                  subtitle: SettingsStrings.settingsAboutSubtitle,
                  value: versionLabel,
                  // TODO(logic): open about sheet (wired in the next commit).
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              versionLabel == null
                  ? SharedStrings.appTitle
                  : '${SharedStrings.appTitle}'
                        '${CollectionDetailsStrings.metaSeparator}'
                        '$versionLabel',
              textAlign: TextAlign.center,
              style: context.text.bodySm.copyWith(color: c.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
