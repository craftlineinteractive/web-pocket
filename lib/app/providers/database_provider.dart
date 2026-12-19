import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/database/connection.dart';

/// The single app-wide database. Closed when the provider container disposes.
///
/// Tests override this provider with an in-memory database.
final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>((Ref ref) {
  final AppDatabase database = AppDatabase(openAppDatabaseConnection());
  ref.onDispose(database.close);
  return database;
});
