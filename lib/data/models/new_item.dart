import 'item_type.dart';

/// Input for creating a saved item. Pure Dart, validated in the repository.
class NewItem {
  const NewItem({
    required this.type,
    this.title = '',
    this.url,
    this.description,
    this.source,
    this.collectionId,
    this.isFavorite = false,
    this.tagNames = const <String>[],
  });

  final ItemType type;
  final String title;
  final String? url;
  final String? description;
  final String? source;
  final String? collectionId;
  final bool isFavorite;
  final List<String> tagNames;
}

/// Input for updating an item. The type never changes after creation.
///
/// [tagNames] null keeps the current tags; an empty list clears them.
class ItemUpdate {
  const ItemUpdate({
    required this.id,
    required this.title,
    this.url,
    this.description,
    this.collectionId,
    required this.isFavorite,
    this.tagNames,
  });

  final String id;
  final String title;
  final String? url;
  final String? description;

  /// Null means unfiled.
  final String? collectionId;
  final bool isFavorite;
  final List<String>? tagNames;
}
