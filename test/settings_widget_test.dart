import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webpocket/app/app.dart';
import 'package:webpocket/app/providers/backup_providers.dart';
import 'package:webpocket/app/providers/database_provider.dart';
import 'package:webpocket/app/providers/settings_providers.dart';
import 'package:webpocket/core/theme/app_theme.dart';
import 'package:webpocket/data/backup/backup_models.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/models/app_settings.dart';
import 'package:webpocket/data/repositories/settings_repository.dart';
import 'package:webpocket/data/repositories/storage_repository.dart';
import 'package:webpocket/data/seed/debug_seed.dart';
import 'package:webpocket/data/services/backup_file_gateway.dart';
import 'package:webpocket/features/settings/presentation/settings_screen.dart';
import 'package:webpocket/features/settings/presentation/widgets/storage_sheet.dart';

class _FakeStorageRepository implements StorageRepository {
  _FakeStorageRepository(this.snapshot);

  StorageSnapshot snapshot;
  int clearCount = 0;

  @override
  Future<StorageSnapshot> read() async => snapshot;

  @override
  Future<void> clearCache() async {
    clearCount++;
    snapshot = StorageSnapshot(
      dbFileBytes: snapshot.dbFileBytes,
      walBytes: 0,
      shmBytes: 0,
      cacheBytes: 0,
      itemCount: snapshot.itemCount,
      collectionCount: snapshot.collectionCount,
      tagCount: snapshot.tagCount,
    );
  }
}

class _FakeGateway implements BackupFileGateway {
  String? pickedText;
  Object? pickError;
  int pickCalls = 0;
  String? savedText;
  String? savedFileName;
  Object? saveError;
  bool saveResult = true;

  @override
  Future<String?> pickBackupText() async {
    pickCalls++;
    if (pickError != null) throw pickError!;
    return pickedText;
  }

  @override
  Future<bool> saveBackupText({
    required String fileName,
    required String text,
  }) async {
    savedFileName = fileName;
    savedText = text;
    if (saveError != null) throw saveError!;
    return saveResult;
  }
}

void main() {
  late AppDatabase database;
  late MemorySettingsRepository settingsRepo;
  late _FakeStorageRepository storageRepo;
  late _FakeGateway gateway;

  setUp(() {
    database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    settingsRepo = MemorySettingsRepository();
    storageRepo = _FakeStorageRepository(
      const StorageSnapshot(
        dbFileBytes: 2048,
        walBytes: 1024,
        shmBytes: 512,
        cacheBytes: 1536,
        itemCount: 7,
        collectionCount: 2,
        tagCount: 3,
      ),
    );
    gateway = _FakeGateway();
  });

  tearDown(() async {
    await database.close();
  });

  overrides() => [
    databaseProvider.overrideWithValue(database),
    settingsRepositoryProvider.overrideWithValue(settingsRepo),
    storageRepositoryProvider.overrideWithValue(storageRepo),
    backupFileGatewayProvider.overrideWithValue(gateway),
    appVersionProvider.overrideWith(
      (Ref ref) async => const AppVersion(version: '0.1.0', buildNumber: '1'),
    ),
  ];

  Future<void> pumpSettings(
    WidgetTester tester, {
    Size? size,
    double textScale = 1.0,
    Brightness brightness = Brightness.light,
  }) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapRow(WidgetTester tester, String label) async {
    final Finder finder = find.text(label).first;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  String backupJson(List<Map<String, Object?>> items) => jsonEncode(
    <String, Object?>{
      'format': kBackupFormat,
      'formatVersion': 1,
      'schemaVersion': 1,
      'exportedAt': '2026-12-20T09:00:00.000Z',
      'appVersion': '0.1.0',
      'collections': <Object?>[],
      'tags': <Object?>[],
      'items': items,
    },
  );

  Map<String, Object?> backupItem(String id) => <String, Object?>{
    'id': id,
    'type': 'article',
    'title': 'Imported $id',
    'url': 'https://example.com/$id',
    'source': null,
    'description': null,
    'collectionId': null,
    'tagNames': <String>[],
    'isFavorite': false,
    'thumbnailKey': null,
    'createdAt': '2026-12-01T10:00:00.000Z',
    'updatedAt': '2026-12-02T10:00:00.000Z',
  };

  Future<void> dismissSnackBars(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('shows live storage, cache and version values', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    expect(find.text('3.5 KB'), findsOneWidget);
    expect(find.text('1.5 KB'), findsOneWidget);
    expect(find.text('Version 0.1.0'), findsWidgets);
    expect(find.text('Web Pocket • Version 0.1.0'), findsOneWidget);
  });

  testWidgets('theme picker changes the app theme live and persists', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(overrides: overrides(), child: const WebPocketApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('System Default'), findsOneWidget);

    await tapRow(tester, 'Theme');
    expect(find.text('Light'), findsOneWidget);
    await tapRow(tester, 'Dark');
    expect(settingsRepo.load().themeMode, AppThemeSetting.dark);
    expect(find.text('Dark'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    // A new app instance starts directly in the saved theme.
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: overrides(),
        child: const WebPocketApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('storage sheet shows database parts, cache and counts', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    await tapRow(tester, 'Storage Management');
    final Finder sheet = find.byType(StorageSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text));
    expect(inSheet('Database'), findsOneWidget);
    expect(inSheet('3.5 KB'), findsOneWidget);
    expect(inSheet('db 2.0 KB · WAL 1.0 KB · SHM 512 B'), findsOneWidget);
    expect(inSheet('Cache'), findsOneWidget);
    expect(inSheet('1.5 KB'), findsOneWidget);
    expect(inSheet('Items'), findsOneWidget);
    expect(inSheet('7'), findsOneWidget);
    expect(inSheet('Collections'), findsOneWidget);
    expect(inSheet('2'), findsOneWidget);
    expect(inSheet('Tags'), findsOneWidget);
    expect(inSheet('3'), findsOneWidget);
  });

  testWidgets('clear cache confirms, clears and refreshes the row', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    await tapRow(tester, 'Clear Cache');
    expect(find.text('Clear cache?'), findsOneWidget);
    expect(
      find.text(
        'Temporary files (1.5 KB) will be removed. '
        'Your saved content is not affected.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(storageRepo.clearCount, 1);
    expect(find.text('Cache cleared.'), findsOneWidget);
    expect(find.text('0 B'), findsOneWidget);
    await dismissSnackBars(tester);
  });

  testWidgets('clear cache reports honestly when the cache is empty', (
    WidgetTester tester,
  ) async {
    storageRepo.snapshot = StorageSnapshot(
      dbFileBytes: storageRepo.snapshot.dbFileBytes,
      walBytes: storageRepo.snapshot.walBytes,
      shmBytes: storageRepo.snapshot.shmBytes,
      cacheBytes: 0,
      itemCount: storageRepo.snapshot.itemCount,
      collectionCount: storageRepo.snapshot.collectionCount,
      tagCount: storageRepo.snapshot.tagCount,
    );
    await pumpSettings(tester);
    await tapRow(tester, 'Clear Cache');
    expect(find.text('Clear cache?'), findsNothing);
    expect(find.text('Cache is already empty.'), findsOneWidget);
    expect(storageRepo.clearCount, 0);
    await dismissSnackBars(tester);
  });

  testWidgets('delete all data confirms, wipes tables and refreshes', (
    WidgetTester tester,
  ) async {
    await seedSampleData(database, now: DateTime.now());
    await pumpSettings(tester);
    await tapRow(tester, 'Data Management');
    expect(find.text('Delete All Data'), findsOneWidget);
    await tapRow(tester, 'Delete All Data');
    expect(find.text('Delete all data?'), findsOneWidget);
    await tester.tap(find.text('Delete All'));
    await tester.pumpAndSettle();
    expect(find.text('All data deleted.'), findsOneWidget);
    expect(await database.itemDao.countAll(), 0);
    expect(await database.collectionDao.countAll(), 0);
    expect(await database.tagDao.countAll(), 0);
    await dismissSnackBars(tester);
  });

  testWidgets('privacy, permissions, help, feedback and about sheets', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);

    await tapRow(tester, 'Privacy');
    expect(
      find.textContaining('stay in the local database on this device'),
      findsOneWidget,
    );
    expect(find.text('Not available yet'), findsOneWidget);
    await tapRow(tester, 'Privacy policy');
    expect(find.text('Not available yet'), findsOneWidget);
    await dismissSnackBars(tester);

    await tapRow(tester, 'Permissions');
    expect(
      find.text('Web Pocket requests no Android permissions.'),
      findsOneWidget,
    );
    expect(find.text('Not requested'), findsNWidgets(6));
    await tester.tap(find.byTooltip('Close dialog'));
    await tester.pumpAndSettle();

    await tapRow(tester, 'Help & Support');
    expect(find.text('Help center'), findsOneWidget);
    expect(find.text('Email support'), findsOneWidget);
    expect(find.text('Not available yet'), findsNWidgets(2));
    await tapRow(tester, 'Help center');
    expect(find.text('Not available yet'), findsOneWidget);
    await dismissSnackBars(tester);

    await tapRow(tester, 'Send Feedback');
    expect(find.text('Not available yet'), findsOneWidget);
    await tapRow(tester, 'Email support');
    expect(find.text('Not available yet'), findsOneWidget);
    await dismissSnackBars(tester);

    await tapRow(tester, 'About');
    expect(find.text('Application'), findsOneWidget);
    expect(find.text('Web Pocket'), findsWidgets);
    expect(find.text('Version'), findsOneWidget);
    expect(find.text('Build'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Open source licenses'), findsOneWidget);
    await tapRow(tester, 'Open source licenses');
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('backup sheet exports with the documented file name', (
    WidgetTester tester,
  ) async {
    await seedSampleData(database, now: DateTime.now());
    await pumpSettings(tester);
    await tapRow(tester, 'Backup & Restore');
    expect(find.text('Export Backup'), findsOneWidget);
    expect(find.text('Import Backup'), findsOneWidget);
    await tapRow(tester, 'Export Backup');
    expect(gateway.savedFileName, startsWith('web-pocket-backup-'));
    expect(gateway.savedFileName, endsWith('.json'));
    expect(gateway.savedText, contains('"format":"web-pocket-backup"'));
    expect(find.text('Backup saved.'), findsOneWidget);
    await dismissSnackBars(tester);
  });

  testWidgets('import merges the picked file and shows the result sheet', (
    WidgetTester tester,
  ) async {
    await seedSampleData(database, now: DateTime.now());
    final int before = await database.itemDao.countAll();
    gateway.pickedText = backupJson(<Map<String, Object?>>[
      backupItem('imported-1'),
    ]);
    await pumpSettings(tester);
    await tester.ensureVisible(find.text('Import Content'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Import Content'));
      for (int i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (await database.itemDao.countAll() > before) break;
      }
    });
    await tester.pumpAndSettle();
    expect(await database.itemDao.countAll(), before + 1);
    expect(find.text('Import complete'), findsOneWidget);
    expect(find.text('Items added'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Import complete'), findsNothing);
  });

  testWidgets('import errors show copy and cancel stays silent', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);

    gateway.pickedText = null;
    await tester.ensureVisible(find.text('Import Content'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import Content'));
    await tester.pumpAndSettle();
    expect(gateway.pickCalls, 1);
    expect(find.byType(SnackBar), findsNothing);

    gateway.pickError = const BackupException(BackupErrorCode.tooLarge);
    await tester.tap(find.text('Import Content'));
    await tester.pumpAndSettle();
    expect(
      find.text('This file is larger than 50 MB. Nothing was imported.'),
      findsOneWidget,
    );
    await dismissSnackBars(tester);

    gateway.pickError = null;
    gateway.pickedText = '{broken';
    await tester.runAsync(() async {
      await tester.tap(find.text('Import Content'));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pumpAndSettle();
    expect(
      find.text('This file is not a valid backup. Nothing was imported.'),
      findsOneWidget,
    );
    await dismissSnackBars(tester);
  });

  testWidgets('export write failure shows the write error', (
    WidgetTester tester,
  ) async {
    gateway.saveError = const BackupException(BackupErrorCode.writeFailed);
    await pumpSettings(tester);
    await tapRow(tester, 'Export Content');
    expect(find.text('Could not save the backup file.'), findsOneWidget);
    await dismissSnackBars(tester);
  });

  testWidgets('S09 and its sheets fit at required sizes and scales', (
    WidgetTester tester,
  ) async {
    const List<Size> sizes = <Size>[
      Size(360, 640),
      Size(412, 915),
      Size(411, 851),
    ];
    for (final Brightness brightness in Brightness.values) {
      for (final Size size in sizes) {
        for (final double scale in <double>[1.0, 1.3]) {
          await pumpSettings(
            tester,
            size: size,
            textScale: scale,
            brightness: brightness,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'S09 overflow at $size scale $scale ${brightness.name}',
          );
        }
      }
    }
    // Every new sheet at every required size, scale and theme.
    for (final Brightness brightness in Brightness.values) {
      for (final Size size in sizes) {
        for (final double scale in <double>[1.0, 1.3]) {
          await pumpSettings(
            tester,
            size: size,
            textScale: scale,
            brightness: brightness,
          );
          for (final String row in <String>[
            'Storage Management',
            'Backup & Restore',
            'Data Management',
            'Privacy',
            'Permissions',
            'Help & Support',
            'Send Feedback',
            'About',
          ]) {
            await tapRow(tester, row);
            expect(
              tester.takeException(),
              isNull,
              reason:
                  'sheet "$row" overflow at $size scale $scale '
                  '${brightness.name}',
            );
            await tester.tap(find.byTooltip('Close dialog'));
            await tester.pumpAndSettle();
          }
        }
      }
    }
  });
}
