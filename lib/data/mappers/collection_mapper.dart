import '../database/app_database.dart';
import '../models/collection.dart';

DateTime _utcFromMillis(int millis) =>
    DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

/// Maps a Drift collection row to the [Collection] domain model.
Collection mapCollectionRow(CollectionRow row) {
  return Collection(
    id: row.id,
    name: row.name,
    iconKey: row.iconKey,
    colorHex: row.colorHex,
    description: row.description,
    createdAt: _utcFromMillis(row.createdAt),
    updatedAt: _utcFromMillis(row.updatedAt),
  );
}
