import '../../data/backup/backup_models.dart';
import '../../data/models/app_settings.dart';
import '../constants/app_strings.dart';
import '../widgets/sort_options_sheet.dart';

/// Visible label for the S09 Theme row value.
String themeSettingLabel(AppThemeSetting setting) {
  return switch (setting) {
    AppThemeSetting.system => SettingsStrings.settingsThemeSystem,
    AppThemeSetting.light => SettingsStrings.settingsThemeLight,
    AppThemeSetting.dark => SettingsStrings.settingsThemeDark,
  };
}

/// Choices shown in the S09 theme picker sheet.
const List<SortChoice<AppThemeSetting>> themeSettingChoices =
    <SortChoice<AppThemeSetting>>[
      SortChoice(
        value: AppThemeSetting.system,
        label: SettingsStrings.settingsThemeSystem,
      ),
      SortChoice(
        value: AppThemeSetting.light,
        label: SettingsStrings.settingsThemeLight,
      ),
      SortChoice(
        value: AppThemeSetting.dark,
        label: SettingsStrings.settingsThemeDark,
      ),
    ];

/// User-facing copy for a backup failure code.
String backupErrorLabel(BackupErrorCode code) {
  return switch (code) {
    BackupErrorCode.corrupt => SettingsStrings.settingsBackupErrorCorrupt,
    BackupErrorCode.wrongFormat => SettingsStrings.settingsBackupErrorWrongFormat,
    BackupErrorCode.newerFormat ||
    BackupErrorCode.newerSchema => SettingsStrings.settingsBackupErrorNewer,
    BackupErrorCode.unsupportedSchema =>
      SettingsStrings.settingsBackupErrorUnsupported,
    BackupErrorCode.tooLarge => SettingsStrings.settingsBackupErrorTooLarge,
    BackupErrorCode.writeFailed => SettingsStrings.settingsBackupErrorWrite,
  };
}
