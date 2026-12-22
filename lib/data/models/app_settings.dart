import 'sort_order.dart';

/// Theme choice stored in the settings repository (pure Dart, no Flutter).
///
/// The UI maps this to `ThemeMode.system` / `light` / `dark`.
enum AppThemeSetting { system, light, dark }

/// Persisted app settings (C4). Every field has a default.
///
/// Only settings that are designed in S09 are stored: the theme choice and
/// the saved sort orders for S02 and S03. S04 sort, chips and search state
/// stay per session, and the notification switch has no feature yet.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeSetting.system,
    this.savedSort = ItemSort.newest,
    this.collectionsSort = CollectionSort.newest,
  });

  final AppThemeSetting themeMode;
  final ItemSort savedSort;
  final CollectionSort collectionsSort;

  AppSettings copyWith({
    AppThemeSetting? themeMode,
    ItemSort? savedSort,
    CollectionSort? collectionsSort,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      savedSort: savedSort ?? this.savedSort,
      collectionsSort: collectionsSort ?? this.collectionsSort,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AppSettings &&
        themeMode == other.themeMode &&
        savedSort == other.savedSort &&
        collectionsSort == other.collectionsSort;
  }

  @override
  int get hashCode => Object.hash(themeMode, savedSort, collectionsSort);
}
