import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/backup_repository.dart';
import '../../data/repositories/collection_repository.dart';
import '../../data/repositories/drift_backup_repository.dart';
import '../../data/repositories/drift_collection_repository.dart';
import '../../data/repositories/drift_item_repository.dart';
import '../../data/repositories/drift_search_history_repository.dart';
import '../../data/repositories/drift_tag_repository.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/search_history_repository.dart';
import '../../data/repositories/tag_repository.dart';
import 'clock_provider.dart';
import 'database_provider.dart';

/// Repository interfaces wired to their Drift implementations.
final Provider<ItemRepository> itemRepositoryProvider =
    Provider<ItemRepository>((Ref ref) {
      final db = ref.watch(databaseProvider);
      return DriftItemRepository(
        itemDao: db.itemDao,
        tagDao: db.tagDao,
        collectionDao: db.collectionDao,
        clock: ref.watch(clockProvider),
        limitPolicy: ref.watch(limitPolicyProvider),
      );
    });

final Provider<CollectionRepository> collectionRepositoryProvider =
    Provider<CollectionRepository>((Ref ref) {
      final db = ref.watch(databaseProvider);
      return DriftCollectionRepository(
        collectionDao: db.collectionDao,
        clock: ref.watch(clockProvider),
        limitPolicy: ref.watch(limitPolicyProvider),
      );
    });

final Provider<TagRepository> tagRepositoryProvider = Provider<TagRepository>((
  Ref ref,
) {
  final db = ref.watch(databaseProvider);
  return DriftTagRepository(tagDao: db.tagDao, clock: ref.watch(clockProvider));
});

final Provider<BackupRepository> backupRepositoryProvider =
    Provider<BackupRepository>((Ref ref) {
      return DriftBackupRepository(database: ref.watch(databaseProvider));
    });

final Provider<SearchHistoryRepository> searchHistoryRepositoryProvider =
    Provider<SearchHistoryRepository>((Ref ref) {
      final db = ref.watch(databaseProvider);
      return DriftSearchHistoryRepository(
        historyDao: db.searchHistoryDao,
        clock: ref.watch(clockProvider),
      );
    });
