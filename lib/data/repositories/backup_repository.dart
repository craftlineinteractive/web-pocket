import '../backup/backup_models.dart';

/// Backup, restore and wipe contract (pure Dart).
abstract interface class BackupRepository {
  /// Builds the backup JSON string from the current library. Search history
  /// and settings are not included.
  Future<String> exportJson({
    required String appVersion,
    DateTime? exportedAt,
  });

  /// Validates and imports [json] in one transaction (Merge). Existing item
  /// ids are skipped; collections match by case-insensitive name; unknown
  /// collection references become unfiled. Any failure writes nothing.
  Future<BackupImportSummary> importJson(String json);

  /// Imports an already validated backup in one transaction (Merge).
  /// The UI validates with `compute(validateBackupJson, json)` off the UI
  /// thread and passes the result here so parsing runs once.
  Future<BackupImportSummary> importValidated(ValidatedBackup backup);

  /// Deletes items, item tags, tags, collections and search history in one
  /// transaction. Settings are not touched.
  Future<void> deleteAllData();
}
