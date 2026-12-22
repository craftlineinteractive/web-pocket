/// Storage usage snapshot for S09 Storage Management (pure Dart).
class StorageSnapshot {
  const StorageSnapshot({
    required this.dbFileBytes,
    required this.walBytes,
    required this.shmBytes,
    required this.cacheBytes,
    required this.itemCount,
    required this.collectionCount,
    required this.tagCount,
  });

  /// Main SQLite file size.
  final int dbFileBytes;

  /// SQLite write-ahead log (`-wal`) size.
  final int walBytes;

  /// SQLite shared-memory (`-shm`) file size.
  final int shmBytes;

  /// Temporary cache directory size.
  final int cacheBytes;

  final int itemCount;
  final int collectionCount;
  final int tagCount;

  /// Total database footprint: db + wal + shm.
  int get databaseBytes => dbFileBytes + walBytes + shmBytes;
}

/// Reads storage usage and clears the temporary cache directory.
abstract interface class StorageRepository {
  Future<StorageSnapshot> read();
  Future<void> clearCache();
}
