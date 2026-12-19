import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// File name stem of the local SQLite database.
const String kDatabaseName = 'web_pocket';

/// Opens the on-device SQLite database.
///
/// Foreign keys are disabled by default in SQLite, so every connection enables
/// them in its setup callback. `AppDatabase` also sets the pragma in
/// `beforeOpen` so in-memory test databases behave the same way.
QueryExecutor openAppDatabaseConnection() {
  return driftDatabase(
    name: kDatabaseName,
    native: DriftNativeOptions(
      setup: (db) => db.execute('PRAGMA foreign_keys = ON'),
    ),
  );
}
