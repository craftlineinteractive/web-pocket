import 'dart:convert';

import '../domain/tag_normalizer.dart';
import '../domain/validators.dart';
import '../models/item_type.dart';
import 'backup_models.dart';

/// Parses and validates a backup JSON string. Pure Dart (safe for `compute`).
///
/// File-level problems throw [BackupException]. Invalid single records are
/// skipped and counted in [ValidatedBackup.skippedInvalid]; duplicate ids
/// inside the file keep the first record and count the rest as skipped.
ValidatedBackup validateBackupJson(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } catch (_) {
    throw const BackupException(BackupErrorCode.corrupt, 'json');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const BackupException(BackupErrorCode.corrupt, 'root');
  }
  if (decoded['format'] != kBackupFormat) {
    throw const BackupException(BackupErrorCode.wrongFormat);
  }
  final int? formatVersion = _asInt(decoded['formatVersion']);
  if (formatVersion == null || formatVersion < 1) {
    throw const BackupException(BackupErrorCode.corrupt, 'formatVersion');
  }
  if (formatVersion > kBackupFormatVersion) {
    throw BackupException(
      BackupErrorCode.newerFormat,
      'formatVersion $formatVersion',
    );
  }
  if (formatVersion != kBackupFormatVersion) {
    throw const BackupException(BackupErrorCode.unsupportedSchema);
  }
  final int? schemaVersion = _asInt(decoded['schemaVersion']);
  if (schemaVersion == null || schemaVersion < 1) {
    throw const BackupException(BackupErrorCode.corrupt, 'schemaVersion');
  }
  if (schemaVersion > kBackupSchemaVersion) {
    throw BackupException(
      BackupErrorCode.newerSchema,
      'schemaVersion $schemaVersion',
    );
  }
  final Object? rawCollections = decoded['collections'];
  final Object? rawTags = decoded['tags'];
  final Object? rawItems = decoded['items'];
  if (rawCollections is! List ||
      rawTags is! List ||
      rawItems is! List) {
    throw const BackupException(BackupErrorCode.corrupt, 'missingFields');
  }

  int skipped = 0;
  final Set<String> collectionIds = <String>{};
  final Set<String> tagIds = <String>{};
  final Set<String> tagNames = <String>{};
  final Set<String> itemIds = <String>{};

  final List<BackupCollection> collections = <BackupCollection>[];
  for (final Object? raw in rawCollections) {
    final BackupCollection? parsed = _collection(raw);
    if (parsed == null || !collectionIds.add(parsed.id)) {
      skipped++;
      continue;
    }
    collections.add(parsed);
  }

  final List<BackupTag> tags = <BackupTag>[];
  for (final Object? raw in rawTags) {
    final BackupTag? parsed = _tag(raw);
    final String? lower = parsed?.name.toLowerCase();
    if (parsed == null || lower == null) {
      skipped++;
      continue;
    }
    if (!tagIds.add(parsed.id) || !tagNames.add(lower)) {
      skipped++;
      continue;
    }
    tags.add(parsed);
  }

  final List<BackupItem> items = <BackupItem>[];
  for (final Object? raw in rawItems) {
    final BackupItem? parsed = _item(raw);
    if (parsed == null || !itemIds.add(parsed.id)) {
      skipped++;
      continue;
    }
    items.add(parsed);
  }

  return ValidatedBackup(
    collections: collections,
    tags: tags,
    items: items,
    skippedInvalid: skipped,
  );
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num && value == value.roundToDouble()) return value.toInt();
  return null;
}

int? _timestamp(Object? value) {
  if (value is String) {
    final DateTime? parsed = DateTime.tryParse(value);
    return parsed?.toUtc().millisecondsSinceEpoch;
  }
  return _asInt(value);
}

BackupCollection? _collection(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final Object? id = raw['id'];
  final Object? name = raw['name'];
  final int? createdAt = _timestamp(raw['createdAt']);
  final int? updatedAt = _timestamp(raw['updatedAt']);
  if (id is! String || id.trim().isEmpty || name is! String) return null;
  if (createdAt == null || updatedAt == null) return null;
  final String validName;
  final String? description;
  try {
    validName = validateCollectionName(name);
    description = validateCollectionDescription(
      raw['description'] is String ? raw['description'] as String : null,
    );
  } catch (_) {
    return null;
  }
  final Object? icon = raw['iconKey'];
  final Object? color = raw['colorHex'];
  return BackupCollection(
    id: id,
    name: validName,
    iconKey: icon is String && icon.trim().isNotEmpty ? icon.trim() : 'folder',
    colorHex: color is String ? color : null,
    description: description,
    createdAtMs: createdAt,
    updatedAtMs: updatedAt,
  );
}

BackupTag? _tag(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final Object? id = raw['id'];
  final Object? name = raw['name'];
  final int? createdAt = _timestamp(raw['createdAt']);
  if (id is! String || id.trim().isEmpty || name is! String) return null;
  if (createdAt == null) return null;
  try {
    return BackupTag(
      id: id,
      name: normalizeTagName(name),
      createdAtMs: createdAt,
    );
  } catch (_) {
    return null;
  }
}

BackupItem? _item(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final Object? id = raw['id'];
  final Object? typeName = raw['type'];
  final Object? title = raw['title'];
  final int? createdAt = _timestamp(raw['createdAt']);
  final int? updatedAt = _timestamp(raw['updatedAt']);
  if (id is! String || id.trim().isEmpty || typeName is! String) return null;
  if (title is! String || createdAt == null || updatedAt == null) return null;
  ItemType? type;
  for (final ItemType value in ItemType.values) {
    if (value.name == typeName) type = value;
  }
  if (type == null) return null;

  final Object? rawUrl = raw['url'];
  final Object? rawSource = raw['source'];
  final Object? rawDesc = raw['description'];
  final Object? rawCollection = raw['collectionId'];
  final Object? rawThumb = raw['thumbnailKey'];
  final Object? rawFavorite = raw['isFavorite'];
  final Object? rawTags = raw['tagNames'];
  if (rawUrl != null && rawUrl is! String) return null;
  if (rawSource != null && rawSource is! String) return null;
  if (rawDesc != null && rawDesc is! String) return null;
  if (rawCollection != null && rawCollection is! String) return null;
  if (rawThumb != null && rawThumb is! String) return null;
  if (rawTags != null && rawTags is! List) return null;

  final String? url;
  final ResolvedTitle resolvedTitle;
  final String? description;
  final List<String> tagNames;
  try {
    // The URL is optional for every type: saved image rows can have no URL,
    // and titles of link types still need either a title or a URL host.
    url = validateUrl(rawUrl as String?, required: false);
    resolvedTitle = validateItemTitle(
      rawTitle: title,
      type: type,
      rawUrl: url,
    );
    description = validateDescription(rawDesc as String?);
    final List<String> rawNames = <String>[
      if (rawTags is List)
        for (final Object? tag in rawTags)
          if (tag is String) tag,
    ];
    tagNames = validateTagNames(rawNames);
  } catch (_) {
    return null;
  }
  final List<String> uniqueTags = <String>[];
  final Set<String> seen = <String>{};
  for (final String name in tagNames) {
    if (seen.add(name.toLowerCase())) uniqueTags.add(name);
  }

  return BackupItem(
    id: id,
    type: type.name,
    title: resolvedTitle.title,
    url: url,
    source: rawSource as String?,
    description: description,
    collectionId: rawCollection as String?,
    isFavorite: rawFavorite is bool ? rawFavorite : false,
    thumbnailKey: rawThumb as String?,
    createdAtMs: createdAt,
    updatedAtMs: updatedAt,
    tagNames: uniqueTags,
  );
}
