import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/app_settings.dart';
import '../../data/models/sort_order.dart';
import '../../data/repositories/settings_repository.dart';

/// Settings storage. `main.dart` overrides this with the SharedPreferences
/// repository loaded before `runApp`; the default is in-memory so widget
/// tests run without platform channels.
final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((Ref ref) => MemorySettingsRepository());

/// App-wide settings state. Built synchronously from [settingsRepositoryProvider]
/// so the saved theme is known on the first frame.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  void setThemeMode(AppThemeSetting mode) {
    if (state.themeMode == mode) return;
    state = state.copyWith(themeMode: mode);
    unawaited(ref.read(settingsRepositoryProvider).saveThemeMode(mode));
  }

  void setSavedSort(ItemSort sort) {
    if (state.savedSort == sort) return;
    state = state.copyWith(savedSort: sort);
    unawaited(ref.read(settingsRepositoryProvider).saveSavedSort(sort));
  }

  void setCollectionsSort(CollectionSort sort) {
    if (state.collectionsSort == sort) return;
    state = state.copyWith(collectionsSort: sort);
    unawaited(ref.read(settingsRepositoryProvider).saveCollectionsSort(sort));
  }
}

final NotifierProvider<SettingsController, AppSettings>
settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Theme applied to `MaterialApp.themeMode`.
final Provider<ThemeMode> themeModeProvider = Provider<ThemeMode>((Ref ref) {
  final AppThemeSetting setting = ref.watch(
    settingsControllerProvider.select((AppSettings s) => s.themeMode),
  );
  return switch (setting) {
    AppThemeSetting.system => ThemeMode.system,
    AppThemeSetting.light => ThemeMode.light,
    AppThemeSetting.dark => ThemeMode.dark,
  };
});
