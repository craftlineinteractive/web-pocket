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
                  value: _snapshot.themeValue,
                  valueEmphasis: true,
                  // TODO(logic): open the theme picker (System/Light/Dark).
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.tune,
                  title: SettingsStrings.settingsAppAppearance,
                  subtitle: SettingsStrings.settingsAppAppearanceSubtitle,
                  // TODO(logic): open the app appearance options.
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
                  // TODO(logic): open backup and restore flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.download,
                  title: SettingsStrings.settingsImport,
                  subtitle: SettingsStrings.settingsImportSubtitle,
                  // TODO(logic): open the import content flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.driveFileMove,
                  title: SettingsStrings.settingsExport,
                  subtitle: SettingsStrings.settingsExportSubtitle,
                  // TODO(logic): open the export content flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.hardDrive,
                  title: SettingsStrings.settingsStorage,
                  subtitle: SettingsStrings.settingsStorageSubtitle,
                  value: _snapshot.storageUsedLabel,
                  compactValue: true,
                  // TODO(logic): open storage management.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.clearCache,
                  title: SettingsStrings.settingsClearCache,
                  subtitle: SettingsStrings.settingsClearCacheSubtitle,
                  value: _snapshot.cacheLabel,
                  compactValue: true,
                  // TODO(logic): clear cached files after confirmation.
                  onTap: () {},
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
                  // TODO(logic): open privacy preferences.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.verifiedUser,
                  title: SettingsStrings.settingsPermissions,
                  subtitle: SettingsStrings.settingsPermissionsSubtitle,
                  // TODO(logic): open application permissions.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.database,
                  title: SettingsStrings.settingsDataManagement,
                  subtitle: SettingsStrings.settingsDataManagementSubtitle,
                  // TODO(logic): open local data management.
                  onTap: () {},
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
                  // TODO(logic): open help and support.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.feedback,
                  title: SettingsStrings.settingsFeedback,
                  subtitle: SettingsStrings.settingsFeedbackSubtitle,
                  // TODO(logic): open the send feedback flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.star,
                  title: SettingsStrings.settingsRate,
                  subtitle: SettingsStrings.settingsRateSubtitle,
                  // TODO(logic): open the store rating flow.
                  onTap: () {},
                ),
                SettingsTile(
                  icon: AppIcons.info,
                  title: SettingsStrings.settingsAbout,
                  subtitle: SettingsStrings.settingsAboutSubtitle,
                  value: _snapshot.versionLabel,
                  // TODO(logic): open the about screen.
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '${SharedStrings.appTitle}${CollectionDetailsStrings.metaSeparator}'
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
