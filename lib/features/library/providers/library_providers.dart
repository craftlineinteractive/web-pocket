import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/models/tag.dart';

/// S02 Saved: all items, newest first.
final StreamProvider<List<SavedItem>> allItemsProvider =
    StreamProvider<List<SavedItem>>((Ref ref) {
      return ref.watch(itemRepositoryProvider).watchAll();
    });

/// S05 Content Details: one item with its tags and collection name.
final itemByIdProvider = StreamProvider.family<SavedItem?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(itemRepositoryProvider).watchById(id);
});

/// Item counts per content type, from SQL GROUP BY.
final StreamProvider<Map<ItemType, int>> itemCountsByTypeProvider =
    StreamProvider<Map<ItemType, int>>((Ref ref) {
      return ref.watch(itemRepositoryProvider).watchCountByType();
    });

/// All tags in creation order.
final StreamProvider<List<Tag>> allTagsProvider = StreamProvider<List<Tag>>((
  Ref ref,
) {
  return ref.watch(tagRepositoryProvider).watchAll();
});
