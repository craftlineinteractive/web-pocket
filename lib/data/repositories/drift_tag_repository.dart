import 'package:uuid/uuid.dart';

import '../clock.dart';
import '../database/app_database.dart';
import '../database/daos/tag_dao.dart';
import '../domain/tag_normalizer.dart';
import '../mappers/tag_mapper.dart';
import '../models/tag.dart';
import 'tag_repository.dart';

/// Drift-backed [TagRepository].
class DriftTagRepository implements TagRepository {
  DriftTagRepository({
    required TagDao tagDao,
    required this.clock,
    this.uuid = const Uuid(),
  }) : _tags = tagDao;

  final TagDao _tags;
  final Clock clock;
  final Uuid uuid;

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

  @override
  Stream<List<Tag>> watchTopTags({int limit = 5}) {
    return _tags.watchTopTagRows(limit: limit).map((List<TagRow> rows) {
      return rows.map(mapTagRow).toList(growable: false);
    });
  }

  @override
  Future<Tag> create(String name) async {
    final String normalized = normalizeTagName(name);
    final TagRow? existing = await _tags.findByName(normalized);
    if (existing != null) return mapTagRow(existing);
    final TagRow row = TagRow(
      id: uuid.v4(),
      name: normalized,
      createdAt: clock().toUtc().millisecondsSinceEpoch,
    );
    await _tags.insertTag(row.toCompanion(false));
    return mapTagRow(row);
  }
}
