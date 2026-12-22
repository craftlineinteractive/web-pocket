part of 'settings_screen.dart';

extension _SettingsActions on _SettingsScreenState {
  Future<void> _pickTheme() async {
    final AppThemeSetting current = ref
        .read(settingsControllerProvider)
        .themeMode;
    final AppThemeSetting? picked = await SortOptionsSheet.show<AppThemeSetting>(
      context,
      title: SettingsStrings.settingsTheme,
      choices: themeSettingChoices,
      selected: current,
    );
    if (picked == null || !mounted) return;
    ref.read(settingsControllerProvider.notifier).setThemeMode(picked);
  }

  Future<void> _openBackupSheet() async {
    if (_busy) return;
    final BackupAction? action = await BackupSheet.show(context);
    if (action == null || !mounted) return;
    switch (action) {
      case BackupAction.export:
        await _exportBackup();
      case BackupAction.import:
        await _importBackup();
    }
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    _setBusy(true);
    try {
      final AppVersion? version = await ref.read(appVersionProvider.future);
      final String json = await ref
          .read(backupRepositoryProvider)
          .exportJson(appVersion: version?.version ?? '');
      final bool saved = await ref
          .read(backupFileGatewayProvider)
          .saveBackupText(
            fileName: backupFileName(DateTime.now()),
            text: json,
          );
      if (saved && mounted) {
        AppFeedback.show(context, SettingsStrings.settingsBackupExportSuccess);
      }
    } on BackupException catch (error) {
      if (mounted) AppFeedback.show(context, backupErrorLabel(error.code));
    } catch (_) {
      if (mounted) {
        AppFeedback.show(context, SettingsStrings.settingsBackupErrorGeneric);
      }
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _importBackup() async {
    if (_busy) return;
    _setBusy(true);
    try {
      final String? text = await ref
          .read(backupFileGatewayProvider)
          .pickBackupText();
      if (text == null || !mounted) return;
      // Parse and validate off the UI thread.
      final ValidatedBackup validated = await compute(
        validateBackupJson,
        text,
      );
      if (!mounted) return;
      final BackupImportSummary summary = await ref
          .read(backupRepositoryProvider)
          .importValidated(validated);
      if (!mounted) return;
      ref.invalidate(storageSnapshotProvider);
      await ImportResultSheet.show(context, summary);
    } on BackupException catch (error) {
      if (mounted) AppFeedback.show(context, backupErrorLabel(error.code));
    } catch (_) {
      if (mounted) {
        AppFeedback.show(context, SettingsStrings.settingsBackupErrorGeneric);
      }
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _openStorage() async {
    ref.invalidate(storageSnapshotProvider);
    await StorageSheet.show(context);
  }

  Future<void> _clearCache() async {
    if (_busy) return;
    _setBusy(true);
    try {
      final StorageRepository storage = ref.read(storageRepositoryProvider);
      final StorageSnapshot before = await storage.read();
      if (!mounted) return;
      if (before.cacheBytes == 0) {
        AppFeedback.show(context, SettingsStrings.settingsClearCacheEmpty);
        return;
      }
      final bool confirmed = await ConfirmDialog.show(
        context,
        title: SettingsStrings.settingsClearCacheConfirmTitle,
        message: SettingsStrings.settingsClearCacheConfirmBody(
          formatBytes(before.cacheBytes),
        ),
        confirmLabel: SettingsStrings.settingsClearCacheConfirmAction,
      );
      if (!confirmed || !mounted) return;
      await storage.clearCache();
      ref.invalidate(storageSnapshotProvider);
      if (mounted) {
        AppFeedback.show(context, SettingsStrings.settingsClearCacheDone);
      }
    } catch (_) {
      if (mounted) {
        AppFeedback.show(context, SettingsStrings.settingsClearCacheFailed);
      }
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _openDataManagement() async {
    if (_busy) return;
    final bool? deleteAll = await DataManagementSheet.show(context);
    if (deleteAll != true || !mounted) return;
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: SettingsStrings.settingsDataManagementDeleteTitle,
      message: SettingsStrings.settingsDataManagementDeleteBody,
      confirmLabel: SettingsStrings.settingsDataManagementDeleteConfirm,
    );
    if (!confirmed || !mounted) return;
    _setBusy(true);
    try {
      await ref.read(backupRepositoryProvider).deleteAllData();
      ref.invalidate(storageSnapshotProvider);
      if (mounted) {
        AppFeedback.show(context, SettingsStrings.settingsDataManagementDeleted);
      }
    } catch (_) {
      if (mounted) {
        AppFeedback.show(
          context,
          SettingsStrings.settingsDataManagementDeleteFailed,
        );
      }
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _openPrivacy() async {
    final bool? unavailable = await PrivacySheet.show(context);
    if (unavailable == true && mounted) {
      AppFeedback.show(context, SettingsStrings.settingsNotAvailable);
    }
  }

  Future<void> _openPermissions() => PermissionsSheet.show(context);

  Future<void> _openHelp() async {
    final bool? unavailable = await HelpSheet.show(context);
    if (unavailable == true && mounted) {
      AppFeedback.show(context, SettingsStrings.settingsNotAvailable);
    }
  }

  Future<void> _openFeedback() async {
    final bool? unavailable = await FeedbackSheet.show(context);
    if (unavailable == true && mounted) {
      AppFeedback.show(context, SettingsStrings.settingsNotAvailable);
    }
  }

  Future<void> _rateApp() => openExternalUrl(context, AppConfig.playStoreUrl);

  Future<void> _openAbout() async {
    final bool? licenses = await AboutSheet.show(context);
    if (licenses != true || !mounted) return;
    final AppVersion? version = ref.read(appVersionProvider).asData?.value;
    showLicensePage(
      context: context,
      applicationName: SharedStrings.appTitle,
      applicationVersion: version == null
          ? null
          : SettingsStrings.settingsVersion(version.version),
    );
  }
}
