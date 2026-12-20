import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;

import '../database/app_database.dart';
import '../database/connection.dart';
import '../domain/url_normalizer.dart';
import 'sample_library_data.dart';

/// Sample library for development and visual review only.
///
/// Inserted on app start only when built with
/// `--dart-define=SEED_SAMPLE_DATA=true` in debug or profile mode. Release
/// builds can never reach this path (`kReleaseMode` is a compile-time
/// constant). A default install starts with an empty library.
const bool kSeedSampleDataFlag = bool.fromEnvironment('SEED_SAMPLE_DATA');

/// Called from `main()`. Does nothing unless the flag is set and the build is
/// not a release build. Idempotent: skips when the database has data.
Future<void> seedDebugDataIfEnabled() async {
  if (kReleaseMode || !kSeedSampleDataFlag) return;
  final AppDatabase database = AppDatabase(openAppDatabaseConnection());
  try {
    await seedSampleDataIfEmpty(database);
  } finally {
    await database.close();
  }
}

/// Inserts the sample library only when items, collections and tags are empty.
Future<bool> seedSampleDataIfEmpty(AppDatabase db, {DateTime? now}) async {
  final bool empty =
      await db.itemDao.countAll() == 0 &&
      await db.collectionDao.countAll() == 0 &&
      await db.tagDao.countAll() == 0;
  if (!empty) return false;
  await seedSampleData(db, now: now);
  return true;
}

/// Inserts the sample library. Used by [seedSampleDataIfEmpty] and tests.
Future<void> seedSampleData(AppDatabase db, {DateTime? now}) async {
  final DateTime reference = (now ?? DateTime.now()).toUtc();

  int ago(int minutes) =>
      reference.subtract(Duration(minutes: minutes)).millisecondsSinceEpoch;

  final List<dynamic> tags = jsonDecode(kSampleTagsJson) as List<dynamic>;
  final List<dynamic> collections =
      jsonDecode(kSampleCollectionsJson) as List<dynamic>;
  final List<dynamic> items = jsonDecode(kSampleItemsJson) as List<dynamic>;

  await db.transaction(() async {
    await db.batch((Batch batch) {
      batch.insertAll(db.tags, <TagsCompanion>[
        for (final dynamic raw in tags)
          TagsCompanion.insert(
            id: (raw as Map<String, dynamic>)['id'] as String,
            name: raw['name'] as String,
            createdAt: ago(raw['ageMinutes'] as int),
          ),
      ]);
      batch.insertAll(db.collections, <CollectionsCompanion>[
        for (final dynamic raw in collections)
          CollectionsCompanion.insert(
            id: (raw as Map<String, dynamic>)['id'] as String,
            name: raw['name'] as String,
            iconKey: raw['iconKey'] as String,
            description: Value<String?>(raw['description'] as String?),
            createdAt: ago(raw['ageMinutes'] as int),
            updatedAt: ago(raw['ageMinutes'] as int),
          ),
      ]);
      batch.insertAll(db.items, <ItemsCompanion>[
        for (final dynamic raw in items)
          ItemsCompanion.insert(
            id: (raw as Map<String, dynamic>)['id'] as String,
            type: raw['type'] as String,
            title: raw['title'] as String,
            url: Value<String?>(raw['url'] as String?),
            normalizedUrl: Value<String?>(
              raw['url'] == null ? null : normalizeUrl(raw['url'] as String),
            ),
            source: Value<String?>(raw['source'] as String?),
            description: Value<String?>(raw['description'] as String?),
            collectionId: Value<String?>(raw['collectionId'] as String?),
            isFavorite: Value<bool>(raw['isFavorite'] as bool),
            createdAt: ago(raw['ageMinutes'] as int),
            updatedAt: ago(raw['ageMinutes'] as int),
            thumbnailKey: Value<String?>(raw['thumbnailKey'] as String?),
          ),
      ]);
      batch.insertAll(db.itemTags, <ItemTagsCompanion>[
        for (final dynamic raw in items)
          for (final dynamic tagId
              in (raw as Map<String, dynamic>)['tagIds'] as List<dynamic>)
            ItemTagsCompanion.insert(
              itemId: raw['id'] as String,
              tagId: tagId as String,
            ),
      ]);
    });
  });
}
