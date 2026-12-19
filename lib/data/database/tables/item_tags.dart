import 'package:drift/drift.dart';

import 'items.dart';
import 'tags.dart';

/// Join table between saved items and tags.
///
/// Deleting an item or a tag removes its rows here (ON DELETE CASCADE).
@TableIndex(name: 'idx_item_tags_tag_id', columns: <Symbol>{#tagId})
@DataClassName('ItemTagRow')
class ItemTags extends Table {
  TextColumn get itemId =>
      text().references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{itemId, tagId};
}
