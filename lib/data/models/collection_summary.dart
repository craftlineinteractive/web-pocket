import 'collection.dart';
import 'item_type.dart';

/// A collection plus its derived item count and cover preview types.
///
/// Counts come from SQL, never from a stored column.
class CollectionSummary {
  const CollectionSummary({
    required this.collection,
    required this.itemCount,
    this.previewTypes = const <ItemType>[],
  });

  final Collection collection;
  final int itemCount;

  /// Types of the newest (up to) two items, for the S03 grid cover preview.
  final List<ItemType> previewTypes;
}
