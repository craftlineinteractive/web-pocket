import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import '../database/connection.dart';
import 'storage_repository.dart';

/// Real storage reader: SQLite files on disk, the temporary cache directory
/// and row counts from the database.
class DeviceStorageRepository implements StorageRepository {
  DeviceStorageRepository({
    required AppDatabase database,
    Future<Directory> Function()? documentsDirectory,
    Future<Directory> Function()? temporaryDirectory,
  }) : _db = database,
       _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory;

  final AppDatabase _db;
  final Future<Directory> Function() _documentsDirectory;
  final Future<Directory> Function() _temporaryDirectory;

  @override
  Future<StorageSnapshot> read() async {
    final Directory docs = await _documentsDirectory();
    final String dbPath = p.join(docs.path, '$kDatabaseName.sqlite');
    final int dbFileBytes = await _fileSize(dbPath);
    final int walBytes = await _fileSize('$dbPath-wal');
    final int shmBytes = await _fileSize('$dbPath-shm');
    final int cacheBytes = await _directorySize(await _temporaryDirectory());
    return StorageSnapshot(
      dbFileBytes: dbFileBytes,
      walBytes: walBytes,
      shmBytes: shmBytes,
      cacheBytes: cacheBytes,
      itemCount: await _countItems(),
      collectionCount: await _countCollections(),
      tagCount: await _countTags(),
    );
  }

  @override
  Future<void> clearCache() async {
    final Directory temp = await _temporaryDirectory();
    if (!await temp.exists()) return;
    await for (final FileSystemEntity entity in temp.list(
      followLinks: false,
    )) {
      try {
        await entity.delete(recursive: true);
      } catch (_) {
        // A file locked by the system stays; the next clear removes it.
      }
    }
  }

  Future<int> _countItems() async {
    final Expression<int> count = _db.items.id.count();
    final TypedResult row = await (_db.selectOnly(
      _db.items,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Future<int> _countCollections() async {
    final Expression<int> count = _db.collections.id.count();
    final TypedResult row = await (_db.selectOnly(
      _db.collections,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Future<int> _countTags() async {
    final Expression<int> count = _db.tags.id.count();
    final TypedResult row = await (_db.selectOnly(
      _db.tags,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  static Future<int> _fileSize(String path) async {
    final File file = File(path);
    try {
      if (!await file.exists()) return 0;
      return await file.length();
    } catch (_) {
      return 0;
    }
  }

  static Future<int> _directorySize(Directory directory) async {
    if (!await directory.exists()) return 0;
    int total = 0;
    try {
      await for (final FileSystemEntity entity in directory.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! File) continue;
        try {
          total += await entity.length();
        } catch (_) {
          // Skip files that disappear while listing.
        }
      }
    } catch (_) {
      return total;
    }
    return total;
  }
}
