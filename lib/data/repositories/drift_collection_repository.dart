import '../database/daos/collection_dao.dart';
import '../database/app_database.dart';
import '../database/streams.dart';
import '../mappers/collection_mapper.dart';
import '../mappers/item_mapper.dart';
import '../models/collection.dart';
import '../models/collection_summary.dart';
import '../models/item_type.dart';
import '../models/library_totals.dart';
import 'collection_repository.dart';

/// Drift-backed [CollectionRepository].
///
/// Counts and cover previews come from one batched
/// `(collection_id, type)` query over items, combined with the collections
/// query. No query is run per collection (no N+1).
class DriftCollectionRepository implements CollectionRepository {
  DriftCollectionRepository({required CollectionDao collectionDao})
    : _collections = collectionDao;

  final CollectionDao _collections;

  @override
  Stream<List<CollectionSummary>> watchAll() {
    return combineLatest2(
      _collections.watchAllRows(),
      _collections.watchItemTypesByCollection(),
      (List<CollectionRow> rows, List<CollectionItemTypeRow> itemTypes) {
        final Map<String, int> counts = <String, int>{};
        final Map<String, List<ItemType>> previews = <String, List<ItemType>>{};
        for (final CollectionItemTypeRow row in itemTypes) {
          counts[row.collectionId] = (counts[row.collectionId] ?? 0) + 1;
          final List<ItemType> preview = previews.putIfAbsent(
            row.collectionId,
            () => <ItemType>[],
          );
          if (preview.length < 2) {
            preview.add(parseItemType(row.type));
          }
        }
        return rows
            .map((CollectionRow row) {
              return CollectionSummary(
                collection: mapCollectionRow(row),
                itemCount: counts[row.id] ?? 0,
                previewTypes: previews[row.id] ?? const <ItemType>[],
              );
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Stream<Collection?> watchById(String id) {
    return _collections.watchByIdRow(id).map((CollectionRow? row) {
      return row == null ? null : mapCollectionRow(row);
    });
  }

  @override
  Stream<LibraryTotals> watchTotals() {
    return _collections.watchTotals().map((
      ({int totalItems, int totalCollections}) totals,
    ) {
      return LibraryTotals(
        totalItems: totals.totalItems,
        totalCollections: totals.totalCollections,
      );
    });
  }
}
