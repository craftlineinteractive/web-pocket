import '../../database/daos/item_dao.dart';
import '../../database/daos/tag_dao.dart';
import '../../mappers/item_mapper.dart';
import '../../mappers/tag_mapper.dart';
import '../../models/item_filter.dart';
import '../../models/item_type.dart';
import '../../models/saved_item.dart';
import '../../models/search_query.dart';
import '../../models/sort_order.dart';
import '../item_repository.dart';
import 'item_read_assembler.dart';

/// Read queries for [ItemRepository], kept out of the write repository to keep
/// both files small. Two queries per emission (joined rows + batched tags).
class ItemReadQueries {
  ItemReadQueries({required ItemDao itemDao, required TagDao tagDao})
    : _items = itemDao,
      _tags = tagDao;

  final ItemDao _items;
  final TagDao _tags;

  /// Lower time bound (UTC ms) for the date-saved filter, or `null` for any.
  int? _createdAfterMs(DateSavedFilter filter, DateTime now) {
    if (filter == DateSavedFilter.anyTime) return null;
    switch (filter) {
      case DateSavedFilter.anyTime:
        return null;
      case DateSavedFilter.today:
        final DateTime local = now.toLocal();
        return DateTime(
          local.year,
          local.month,
          local.day,
        ).toUtc().millisecondsSinceEpoch;
      case DateSavedFilter.last7Days:
        return now
            .toUtc()
            .subtract(const Duration(days: 7))
            .millisecondsSinceEpoch;
      case DateSavedFilter.last30Days:
        return now
            .toUtc()
            .subtract(const Duration(days: 30))
            .millisecondsSinceEpoch;
    }
  }

  Stream<List<SavedItem>> watchRecent({required DateTime now, int limit = 3}) {
    return assembleSavedItems(
      _items.watchItemRows(limit: limit),
      _tags.watchItemTagRows(),
    );
  }

  Stream<List<SavedItem>> watchAll({
    required DateTime now,
    ItemSort sort = ItemSort.newest,
    ItemFilter filter = const ItemFilter(),
    int? limit,
  }) {
    return assembleSavedItems(
      _items.watchItemRows(
        filter: filter,
        sort: sort,
        limit: limit,
        createdAfterMs: _createdAfterMs(filter.dateSaved, now),
      ),
      _tags.watchItemTagRows(),
    );
  }

  Stream<List<SavedItem>> watchByCollection(
    String collectionId, {
    required DateTime now,
    ItemSort sort = ItemSort.newest,
    ItemFilter filter = const ItemFilter(),
  }) {
    final ItemFilter scoped = filter.copyWith(collectionId: collectionId);
    return assembleSavedItems(
      _items.watchItemRows(
        filter: scoped,
        sort: sort,
        createdAfterMs: _createdAfterMs(scoped.dateSaved, now),
      ),
      _tags.watchItemTagRows(),
    );
  }

  Stream<List<SavedItem>> search(SearchQuery query, {required DateTime now}) {
    final ItemFilter filter = query.effectiveFilter;
    if (query.isEmpty) {
      if (!filter.hasActiveFilters) {
        return Stream<List<SavedItem>>.value(const <SavedItem>[]);
      }
      return assembleSavedItems(
        _items.watchItemRows(
          filter: filter,
          sort: query.sort ?? ItemSort.newest,
          limit: kSearchResultLimit,
          createdAfterMs: _createdAfterMs(filter.dateSaved, now),
        ),
        _tags.watchItemTagRows(),
      );
    }
    return assembleSavedItems(
      _items.watchSearchRows(
        terms: query.terms,
        limit: kSearchResultLimit,
        filter: filter,
        sort: query.sort,
        createdAfterMs: _createdAfterMs(filter.dateSaved, now),
      ),
      _tags.watchItemTagRows(),
    );
  }

  Stream<SavedItem?> watchById(String id) {
    return _items.watchItemRow(id).asyncMap((ItemWithCollectionRow? row) async {
      if (row == null) return null;
      final tagRows = await _tags.tagsForItem(id);
      return mapItemRow(
        row.item,
        collectionName: row.collection?.name,
        tags: tagRows.map(mapTagRow).toList(growable: false),
      );
    });
  }

  Stream<Map<ItemType, int>> watchCountByType() {
    return _items.watchCountByType().map((Map<String, int> raw) {
      final Map<ItemType, int> counts = <ItemType, int>{
        for (final ItemType type in ItemType.values) type: 0,
      };
      raw.forEach((String type, int count) {
        counts[parseItemType(type)] = count;
      });
      return counts;
    });
  }
}
