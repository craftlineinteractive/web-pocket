import '../models/app_settings.dart';
import '../models/sort_order.dart';

/// Pure-Dart settings storage contract.
///
/// [load] is synchronous so the saved theme can be read before `runApp` and
/// applied on the first frame. Writes are asynchronous and best effort.
abstract interface class SettingsRepository {
  /// Current stored settings, with defaults for missing or unknown values.
  AppSettings load();

  Future<void> saveThemeMode(AppThemeSetting mode);

  Future<void> saveSavedSort(ItemSort sort);

  Future<void> saveCollectionsSort(CollectionSort sort);
}

/// In-memory implementation. Used as the provider default and in tests.
class MemorySettingsRepository implements SettingsRepository {
  MemorySettingsRepository([AppSettings initial = const AppSettings()])
    : _settings = initial;

  AppSettings _settings;

  @override
  AppSettings load() => _settings;

  @override
  Future<void> saveThemeMode(AppThemeSetting mode) async {
    _settings = _settings.copyWith(themeMode: mode);
  }

  @override
  Future<void> saveSavedSort(ItemSort sort) async {
    _settings = _settings.copyWith(savedSort: sort);
  }

  @override
  Future<void> saveCollectionsSort(CollectionSort sort) async {
    _settings = _settings.copyWith(collectionsSort: sort);
  }
}
