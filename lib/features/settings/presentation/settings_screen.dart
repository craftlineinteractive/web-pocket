import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../data/dummy/settings_snapshot.dart';
import 'widgets/settings_section.dart';
import 'widgets/settings_tile.dart';

/// S09 - Settings (replaces the Settings tab placeholder).
///
/// All designed sections and rows are built from `SettingsSnapshot.dummy`.
/// The notifications switch holds visual state only and is never connected to
/// the theme; every row tap is a `TODO(logic)` stub except the Go Pro chip,
/// which opens S10.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({this.tabIndex, super.key});

  final ValueNotifier<int>? tabIndex;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const SettingsSnapshot _snapshot = SettingsSnapshot.dummy;

  bool _notificationsEnabled = _snapshot.notificationsEnabled;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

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
              title: AppStrings.navSettings,
              subtitle: AppStrings.settingsSubtitle,
              boldTitle: true,
              largeSubtitle: true,
              softProChip: true,
              onProTap: () => AppNavigator.openSubscription(context),
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: AppStrings.settingsSectionAppearance,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.palette,
                  title: AppStrings.settingsTheme,
                  subtitle: AppStrings.settingsThemeSubtitle,
                  value: _snapshot.themeValue,
                  valueEmphasis: true,
                  // TODO(logic): open the theme picker (System/Light/Dark).
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.tune,
                  title: AppStrings.settingsAppAppearance,
                  subtitle: AppStrings.settingsAppAppearanceSubtitle,
                  // TODO(logic): open the app appearance options.
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: AppStrings.settingsSectionDataStorage,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.cloudUpload,
                  title: AppStrings.settingsBackup,
                  subtitle: AppStrings.settingsBackupSubtitle,
                  // TODO(logic): open backup and restore flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.download,
                  title: AppStrings.settingsImport,
                  subtitle: AppStrings.settingsImportSubtitle,
                  // TODO(logic): open the import content flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.driveFileMove,
                  title: AppStrings.settingsExport,
                  subtitle: AppStrings.settingsExportSubtitle,
                  // TODO(logic): open the export content flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.hardDrive,
                  title: AppStrings.settingsStorage,
                  subtitle: AppStrings.settingsStorageSubtitle,
                  value: _snapshot.storageUsedLabel,
                  compactValue: true,
                  // TODO(logic): open storage management.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.clearCache,
                  title: AppStrings.settingsClearCache,
                  subtitle: AppStrings.settingsClearCacheSubtitle,
                  value: _snapshot.cacheLabel,
                  compactValue: true,
                  // TODO(logic): clear cached files after confirmation.
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: AppStrings.settingsSectionPrivacy,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.shield,
                  title: AppStrings.settingsPrivacy,
                  subtitle: AppStrings.settingsPrivacySubtitle,
                  // TODO(logic): open privacy preferences.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.verifiedUser,
                  title: AppStrings.settingsPermissions,
                  subtitle: AppStrings.settingsPermissionsSubtitle,
                  // TODO(logic): open application permissions.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.database,
                  title: AppStrings.settingsDataManagement,
                  subtitle: AppStrings.settingsDataManagementSubtitle,
                  // TODO(logic): open local data management.
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: AppStrings.settingsSectionNotifications,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.notifications,
                  title: AppStrings.settingsNotificationsRow,
                  subtitle: AppStrings.settingsNotificationsSubtitle,
                  trailing: AppSwitch(
                    value: _notificationsEnabled,
                    semanticsLabel: AppStrings.settingsNotificationsRow,
                    onChanged: (bool value) =>
                        setState(() => _notificationsEnabled = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: AppStrings.settingsSectionSupport,
              children: <Widget>[
                SettingsTile(
                  icon: AppIcons.supportAgent,
                  title: AppStrings.settingsHelp,
                  subtitle: AppStrings.settingsHelpSubtitle,
                  // TODO(logic): open help and support.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.feedback,
                  title: AppStrings.settingsFeedback,
                  subtitle: AppStrings.settingsFeedbackSubtitle,
                  // TODO(logic): open the send feedback flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.star,
                  title: AppStrings.settingsRate,
                  subtitle: AppStrings.settingsRateSubtitle,
                  // TODO(logic): open the store rating flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.info,
                  title: AppStrings.settingsAbout,
                  subtitle: AppStrings.settingsAboutSubtitle,
                  value: _snapshot.versionLabel,
                  // TODO(logic): open the about screen.
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '${AppStrings.appTitle}${AppStrings.metaSeparator}'
              '${_snapshot.versionLabel}',
              textAlign: TextAlign.center,
              style: context.text.bodySm.copyWith(color: c.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
