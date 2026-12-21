import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../clock.dart';
import '../database/app_database.dart';
import '../database/daos/collection_dao.dart';
import '../database/streams.dart';
import '../domain/domain_exceptions.dart';
import '../domain/validators.dart';
import '../mappers/collection_mapper.dart';
import '../mappers/item_mapper.dart';
import '../models/collection.dart';
import '../models/collection_summary.dart';
import '../models/item_type.dart';
import '../models/library_totals.dart';
import '../models/sort_order.dart';
import '../policy/limit_policy.dart';
import 'collection_repository.dart';

/// Drift-backed [CollectionRepository] (reads and writes).
///
/// Counts and cover previews come from one batched `(collection_id, type)`
/// query over items, combined with the collections query. Writes validate in
/// the domain layer and use the injected [Clock] and [Uuid].
class DriftCollectionRepository implements CollectionRepository {
  DriftCollectionRepository({
    required CollectionDao collectionDao,
    required this.clock,
    required this.limitPolicy,
    this.uuid = const Uuid(),
  }) : _collections = collectionDao;

  final CollectionDao _collections;
  final Clock clock;
  final LimitPolicy limitPolicy;
  final Uuid uuid;

  int _nowMs() => clock().toUtc().millisecondsSinceEpoch;

  @override
  Stream<List<CollectionSummary>> watchAll({
    CollectionSort sort = CollectionSort.newest,
  }) {
    return combineLatest2(
      _collections.watchAllRows(sort: sort),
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

  Future<void> _ensureUniqueName(String name, {String? exceptId}) async {
    final CollectionRow? existing = await _collections.findByName(name);
    if (existing != null && existing.id != exceptId) {
      throw DuplicateException(existing.id);
    }
  }

  @override
  Future<Collection> create(
    String name,
    String iconKey, {
    String? description,
  }) async {
    final String validName = validateCollectionName(name);
    final String? validDesc = validateCollectionDescription(description);
    await _ensureUniqueName(validName);
    if (!await limitPolicy.canAddCollection()) {
      throw const LimitReachedException();
    }
    final int now = _nowMs();
    final CollectionRow row = CollectionRow(
      id: uuid.v4(),
      name: validName,
      iconKey: iconKey,
      description: validDesc,
      createdAt: now,
      updatedAt: now,
    );
    await _collections.insertCollection(row.toCompanion(false));
    return mapCollectionRow(row);
  }

  @override
  Future<Collection> update(
    String id, {
    required String name,
    required String iconKey,
    String? description,
  }) async {
    final CollectionRow? existing = await _collections.findById(id);
    if (existing == null) throw NotFoundException(id);
    final String validName = validateCollectionName(name);
    final String? validDesc = validateCollectionDescription(description);
    await _ensureUniqueName(validName, exceptId: id);
    final int now = _nowMs();
    final CollectionRow row = existing.copyWith(
      name: validName,
      iconKey: iconKey,
      description: Value<String?>(validDesc),
      updatedAt: now,
    );
    await _collections.updateCollection(id, row.toCompanion(false));
    return mapCollectionRow(row);
  }

  @override
  Future<void> delete(String id) async {
    final CollectionRow? existing = await _collections.findById(id);
    if (existing == null) throw NotFoundException(id);
    // Items keep existing: the foreign key sets items.collection_id to null.
    await _collections.deleteCollection(id);
  }
}
