import '../database/app_database.dart';
import '../database/daos/tag_dao.dart';
import '../mappers/tag_mapper.dart';
import '../models/tag.dart';
import 'tag_repository.dart';

/// Drift-backed [TagRepository].
class DriftTagRepository implements TagRepository {
  DriftTagRepository({required TagDao tagDao}) : _tags = tagDao;

  final TagDao _tags;

  @override
  Stream<List<Tag>> watchAll() {
    return _tags.watchAllRows().map((List<TagRow> rows) {
      return rows.map(mapTagRow).toList(growable: false);
    });
  }

  @override
  Stream<List<Tag>> watchForItem(String itemId) {
    return _tags.watchForItemRows(itemId).map((List<TagRow> rows) {
      return rows.map(mapTagRow).toList(growable: false);
    });
  }
}
