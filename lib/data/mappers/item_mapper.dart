import '../database/app_database.dart';
import '../models/item_type.dart';
import '../models/saved_item.dart';
import '../models/tag.dart';

/// Parses a stored type string into an [ItemType], falling back to custom.
ItemType parseItemType(String value) {
  return ItemType.values.firstWhere(
    (ItemType type) => type.name == value,
    orElse: () => ItemType.custom,
  );
}

DateTime _utcFromMillis(int millis) =>
    DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

/// Maps a Drift item row to the [SavedItem] read model.
SavedItem mapItemRow(
  ItemRow row, {
  String? collectionName,
  List<Tag> tags = const <Tag>[],
}) {
  return SavedItem(
    id: row.id,
    type: parseItemType(row.type),
    title: row.title,
    url: row.url,
    source: row.source,
    description: row.description,
    collectionId: row.collectionId,
    collectionName: collectionName,
    isFavorite: row.isFavorite,
    thumbnailKey: row.thumbnailKey,
    createdAt: _utcFromMillis(row.createdAt),
    updatedAt: _utcFromMillis(row.updatedAt),
    tags: tags,
  );
}
