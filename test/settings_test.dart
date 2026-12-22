import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webpocket/app/providers/settings_providers.dart';
import 'package:webpocket/core/utils/backup_file_name.dart';
import 'package:webpocket/core/utils/format_bytes.dart';
import 'package:webpocket/data/models/app_settings.dart';
import 'package:webpocket/data/models/sort_order.dart';
import 'package:webpocket/data/repositories/settings_repository.dart';
import 'package:webpocket/data/repositories/shared_prefs_settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('formatBytes', () {
    test('formats bytes, KB, MB and GB with one decimal', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(1023), '1023 B');
      expect(formatBytes(1024), '1.0 KB');
      expect(formatBytes(1536), '1.5 KB');
      expect(formatBytes(1024 * 1024 * 38 + 400 * 1024), '38.4 MB');
      expect(formatBytes(1024 * 1024 * 1024), '1.0 GB');
    });
  });

  group('backupFileName', () {
    test('uses local time and pads every part', () {
      expect(
        backupFileName(DateTime(2026, 3, 7, 9, 5)),
        'web-pocket-backup-20260307-0905.json',
      );
      expect(
        backupFileName(DateTime(2026, 12, 22, 23, 59)),
        'web-pocket-backup-20261222-2359.json',
      );
    });
  });

  group('AppSettings', () {
    test('defaults, copyWith and equality', () {
      const AppSettings defaults = AppSettings();
      expect(defaults.themeMode, AppThemeSetting.system);
      expect(defaults.savedSort, ItemSort.newest);
      expect(defaults.collectionsSort, CollectionSort.newest);
      final AppSettings changed = defaults.copyWith(
        themeMode: AppThemeSetting.dark,
        savedSort: ItemSort.titleAsc,
      );
      expect(changed.themeMode, AppThemeSetting.dark);
      expect(changed.savedSort, ItemSort.titleAsc);
      expect(changed.collectionsSort, CollectionSort.newest);
      expect(changed, isNot(defaults));
      expect(changed.copyWith(), changed);
    });
  });

  group('SettingsRepository', () {
    test('memory repository starts with defaults and saves values', () async {
      final MemorySettingsRepository repo = MemorySettingsRepository();
      expect(repo.load(), const AppSettings());
      await repo.saveThemeMode(AppThemeSetting.light);
      await repo.saveSavedSort(ItemSort.oldest);
      await repo.saveCollectionsSort(CollectionSort.mostItems);
      expect(
        repo.load(),
        const AppSettings(
          themeMode: AppThemeSetting.light,
          savedSort: ItemSort.oldest,
          collectionsSort: CollectionSort.mostItems,
        ),
      );
    });

    test('shared prefs repository persists theme and sorts', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final SharedPrefsSettingsRepository repo =
          SharedPrefsSettingsRepository(prefs);
      expect(repo.load(), const AppSettings());

      await repo.saveThemeMode(AppThemeSetting.dark);
      await repo.saveSavedSort(ItemSort.titleAsc);
      await repo.saveCollectionsSort(CollectionSort.mostItems);

      // A fresh instance reads the values from the same SharedPreferences,
      // which is what happens after an app restart.
      final AppSettings loaded = SharedPrefsSettingsRepository(
        await SharedPreferences.getInstance(),
      ).load();
      expect(loaded.themeMode, AppThemeSetting.dark);
      expect(loaded.savedSort, ItemSort.titleAsc);
      expect(loaded.collectionsSort, CollectionSort.mostItems);
      expect(prefs.getString(SettingsKeys.themeMode), 'dark');
      expect(prefs.getString(SettingsKeys.savedSort), 'titleAsc');
      expect(prefs.getString(SettingsKeys.collectionsSort), 'mostItems');
    });

    test('unknown stored values fall back to defaults', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SettingsKeys.themeMode: 'sepia',
        SettingsKeys.savedSort: 'bogus',
        SettingsKeys.collectionsSort: '42',
      });
      final AppSettings loaded = SharedPrefsSettingsRepository(
        await SharedPreferences.getInstance(),
      ).load();
      expect(loaded, const AppSettings());
    });
  });

  group('SettingsController', () {
    test('updates state, persists and maps ThemeMode', () async {
      final MemorySettingsRepository repo = MemorySettingsRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      expect(container.read(themeModeProvider), ThemeMode.system);

      container
          .read(settingsControllerProvider.notifier)
          .setThemeMode(AppThemeSetting.dark);
      container
          .read(settingsControllerProvider.notifier)
          .setSavedSort(ItemSort.oldest);
      container
          .read(settingsControllerProvider.notifier)
          .setCollectionsSort(CollectionSort.nameAZ);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(repo.load().themeMode, AppThemeSetting.dark);
      expect(repo.load().savedSort, ItemSort.oldest);
      expect(repo.load().collectionsSort, CollectionSort.nameAZ);

      container
          .read(settingsControllerProvider.notifier)
          .setThemeMode(AppThemeSetting.light);
      expect(container.read(themeModeProvider), ThemeMode.light);
      container
          .read(settingsControllerProvider.notifier)
          .setThemeMode(AppThemeSetting.system);
      expect(container.read(themeModeProvider), ThemeMode.system);
    });
  });
}
