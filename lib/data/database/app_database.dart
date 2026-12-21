import 'package:drift/drift.dart';

import 'daos/collection_dao.dart';
import 'daos/item_dao.dart';
import 'daos/search_history_dao.dart';
import 'daos/tag_dao.dart';
import 'tables/collections.dart';
import 'tables/item_tags.dart';
import 'tables/items.dart';
import 'tables/search_history.dart';
import 'tables/tags.dart';

part 'app_database.g.dart';

/// Local SQLite database (Drift). Schema version 1.
///
/// The app has never shipped publicly, so schema v1 is edited in place
/// without a version bump (uninstall the app to recreate the database).
/// IMPORTANT: from the first public release on, EVERY schema change needs a
/// schemaVersion bump, an onUpgrade migration and a migration test against
/// the snapshots in `drift_schemas/`.
@DriftDatabase(
  tables: <Type>[Items, Collections, Tags, ItemTags, SearchHistory],
  daos: <Type>[ItemDao, CollectionDao, TagDao, SearchHistoryDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Migration skeleton. There are no public releases yet, so v1 is edited
      // in place and there are no older versions to migrate from. From the
      // first public release on, add one step per version bump here, for
      // example:
      //   if (from < 2) {
      //     await m.addColumn(items, items.someNewColumn);
      //   }
      // Schema snapshots live in drift_schemas/ so migrations can be tested
      // with drift_dev's schema helpers before shipping.
    },
    beforeOpen: (OpeningDetails details) async {
      // SQLite disables foreign keys per connection by default. The native
      // connection also sets this in its setup callback; doing it here covers
      // in-memory test databases too.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
