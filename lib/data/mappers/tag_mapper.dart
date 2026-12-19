import '../database/app_database.dart';
import '../models/tag.dart';

/// Maps a Drift tag row to the [Tag] domain model.
Tag mapTagRow(TagRow row) => Tag(id: row.id, name: row.name);
