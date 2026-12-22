/// Backup file constants and validated record types (pure Dart).
library;

const String kBackupFormat = 'web-pocket-backup';
const int kBackupFormatVersion = 1;
const int kBackupSchemaVersion = 1;

/// Maximum accepted backup file size (50 MB). Checked before reading.
const int kBackupMaxBytes = 50 * 1024 * 1024;

/// Stable error codes for backup failures; the UI maps them to copy.
enum BackupErrorCode {
  corrupt,
  wrongFormat,
  newerFormat,
  newerSchema,
  unsupportedSchema,
  tooLarge,
  writeFailed,
}

class BackupException implements Exception {
  const BackupException(this.code, [this.detail]);

  final BackupErrorCode code;
  final String? detail;

  @override
  String toString() => 'BackupException(${code.name}${detail == null ? '' : ': $detail'})';
}

/// Result of one import, shown in the S09 import result sheet.
class BackupImportSummary {
  const BackupImportSummary({
    required this.added,
    required this.skippedDuplicates,
    required this.skippedInvalid,
    required this.collectionsCreated,
    required this.tagsCreated,
  });

  /// Items inserted.
  final int added;

  /// Items skipped because their id already exists in the library.
  final int skippedDuplicates;

  /// Invalid or duplicated records inside the file (collections, tags, items).
  final int skippedInvalid;

  /// New collections created from the file.
  final int collectionsCreated;

  /// New tags created from the file.
  final int tagsCreated;
}

/// A validated collection record from a backup file.
class BackupCollection {
  const BackupCollection({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.colorHex,
    this.description,
  });

  final String id;
  final String name;
  final String iconKey;
  final String? colorHex;
  final String? description;
  final int createdAtMs;
  final int updatedAtMs;
}

/// A validated tag record from a backup file.
class BackupTag {
  const BackupTag({
    required this.id,
    required this.name,
    required this.createdAtMs,
  });

  final String id;
  final String name;
  final int createdAtMs;
}

/// A validated item record from a backup file. Tag names are resolved to tag
/// ids at import time.
class BackupItem {
  const BackupItem({
    required this.id,
    required this.type,
    required this.title,
    required this.isFavorite,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.tagNames,
    this.url,
    this.source,
    this.description,
    this.collectionId,
    this.thumbnailKey,
  });

  final String id;
  final String type;
  final String title;
  final String? url;
  final String? source;
  final String? description;
  final String? collectionId;
  final bool isFavorite;
  final String? thumbnailKey;
  final int createdAtMs;
  final int updatedAtMs;
  final List<String> tagNames;
}

/// A fully validated backup file, ready to apply in one transaction.
class ValidatedBackup {
  const ValidatedBackup({
    required this.collections,
    required this.tags,
    required this.items,
    required this.skippedInvalid,
  });

  final List<BackupCollection> collections;
  final List<BackupTag> tags;
  final List<BackupItem> items;
  final int skippedInvalid;
}
