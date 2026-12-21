import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/sort_order.dart';
import 'settings_repository.dart';

/// SharedPreferences keys for persisted settings. All keys share a namespace.
abstract final class SettingsKeys {
  static const String prefix = 'web_pocket.settings.';
  static const String themeMode = '${prefix}theme_mode';
  static const String savedSort = '${prefix}saved_sort';
  static const String collectionsSort = '${prefix}collections_sort';
}

/// [SettingsRepository] backed by [SharedPreferences].
///
/// The values are read once in the constructor, so [load] is synchronous and
/// the caller can apply them on the first frame. Unknown values fall back to
/// the defaults.
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._prefs) {
    _settings = AppSettings(
      themeMode: _parse(
        _prefs.getString(SettingsKeys.themeMode),
        AppThemeSetting.values,
        AppThemeSetting.system,
      ),
      savedSort: _parse(
        _prefs.getString(SettingsKeys.savedSort),
        ItemSort.values,
        ItemSort.newest,
      ),
      collectionsSort: _parse(
        _prefs.getString(SettingsKeys.collectionsSort),
        CollectionSort.values,
        CollectionSort.newest,
      ),
    );
  }

  final SharedPreferences _prefs;
  late AppSettings _settings;

  static T _parse<T extends Enum>(String? raw, List<T> values, T fallback) {
    if (raw == null) return fallback;
    for (final T value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }

  @override
  AppSettings load() => _settings;

  @override
  Future<void> saveThemeMode(AppThemeSetting mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _prefs.setString(SettingsKeys.themeMode, mode.name);
  }

  @override
  Future<void> saveSavedSort(ItemSort sort) async {
    _settings = _settings.copyWith(savedSort: sort);
    await _prefs.setString(SettingsKeys.savedSort, sort.name);
  }

  @override
  Future<void> saveCollectionsSort(CollectionSort sort) async {
    _settings = _settings.copyWith(collectionsSort: sort);
    await _prefs.setString(SettingsKeys.collectionsSort, sort.name);
  }
}
