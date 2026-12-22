# Web Pocket backup format

A backup is one UTF-8 JSON file with the extension `.json`. The app writes a
file only to the location the user picks in the Android system file picker
(save dialog) and reads a file only after the user picks it in the system file
picker (open dialog). The file is not encrypted.

## File name

`web-pocket-backup-YYYYMMDD-HHmm.json`

The date and time are the local time on the device when the export starts.

## Top-level object

| Field | Type | Meaning |
|---|---|---|
| `format` | string | Always `web-pocket-backup`. |
| `formatVersion` | integer | `1`. The file layout version. |
| `schemaVersion` | integer | `1`. The Drift database schema version at export time. |
| `exportedAt` | string | UTC time in ISO 8601 format, for example `2026-12-22T12:00:00.000Z`. |
| `appVersion` | string | `version` from `pubspec.yaml` at export time, for example `0.1.0`. |
| `collections` | array | Collection records (may be empty). |
| `tags` | array | Tag records (may be empty). |
| `items` | array | Item records (may be empty). |

Search history and app settings are NOT exported.

### Collection record

`id`, `name`, `iconKey`, `colorHex` (string or null), `description` (string or
null), `createdAt` (ISO 8601), `updatedAt` (ISO 8601).

### Tag record

`id`, `name`, `createdAt` (ISO 8601).

### Item record

`id`, `type` (`website`, `social`, `video`, `image`, `article`, `note`,
`custom`), `title`, `url` (string or null), `source` (string or null),
`description` (string or null), `collectionId` (string or null), `tagNames`
(array of strings), `isFavorite` (boolean), `thumbnailKey` (string or null),
`createdAt` (ISO 8601), `updatedAt` (ISO 8601).

## Example

```json
{
  "format": "web-pocket-backup",
  "formatVersion": 1,
  "schemaVersion": 1,
  "exportedAt": "2026-12-22T12:00:00.000Z",
  "appVersion": "0.1.0",
  "collections": [
    {
      "id": "col-reading-list",
      "name": "Reading List",
      "iconKey": "auto_stories",
      "colorHex": null,
      "description": "Longer reads",
      "createdAt": "2026-12-01T10:00:00.000Z",
      "updatedAt": "2026-12-02T10:00:00.000Z"
    }
  ],
  "tags": [
    { "id": "tag-design", "name": "Design", "createdAt": "2026-12-01T10:00:00.000Z" }
  ],
  "items": [
    {
      "id": "item-01",
      "type": "article",
      "title": "A Practical Guide",
      "url": "https://example.com/guide",
      "source": "Example",
      "description": null,
      "collectionId": "col-reading-list",
      "tagNames": ["Design"],
      "isFavorite": true,
      "thumbnailKey": "article",
      "createdAt": "2026-12-01T10:00:00.000Z",
      "updatedAt": "2026-12-02T10:00:00.000Z"
    }
  ]
}
```

## Export

- Runs in the data layer (`DriftBackupRepository.exportJson`).
- Reads collections, tags, item tags and items; tag ids are written as tag
  names in `tagNames`.
- An empty library is allowed: the arrays are empty.
- Cancel in the save dialog: no message. Success: `Backup saved.` Failure:
  `Could not save the backup file.` (or the generic backup error).

## Import

### Before reading

1. The user picks any file with the system file picker.
2. The file size is checked against **50 MB** (`kBackupMaxBytes`, 50 × 1024 ×
   1024 bytes) BEFORE the bytes are read. A larger file shows: "This file is
   larger than 50 MB. Nothing was imported."
3. Cancel: no message.

### Parsing and validation

4. The file is decoded as UTF-8 and parsed/validated off the UI thread with
   `compute(validateBackupJson, text)` (`lib/data/backup/backup_validation.dart`).
5. File-level errors stop the import and write nothing:

| Problem | Message |
|---|---|
| Not valid JSON, not an object, missing `collections`/`tags`/`items` arrays, `formatVersion`/`schemaVersion` below 1 | This file is not a valid backup. Nothing was imported. |
| `format` is not `web-pocket-backup` | This is not a Web Pocket backup file. |
| `formatVersion` or `schemaVersion` greater than supported (1) | This backup needs a newer version of Web Pocket. Nothing was imported. |
| File larger than 50 MB | This file is larger than 50 MB. Nothing was imported. |

6. Record-level validation uses the existing domain validators
   (`validateCollectionName`, `validateCollectionDescription`,
   `normalizeTagName`, `validateUrl`, `validateItemTitle`,
   `validateDescription`, `validateTagNames`). Records that fail are skipped
   and counted in **skipped invalid**; they never crash the import.
   - URLs must be http/https; for example a `javascript:` URL is skipped.
   - Link-type items (`website`, `social`, `video`, `image`, `article`) require
     a URL (`requiresUrl(type)`); an item without one is skipped.
   - Notes and custom items may omit the URL.
   - Duplicate ids inside the file keep the first record; the rest count as
     skipped invalid. Duplicate tag names (case-insensitive) inside the file
     also count as skipped invalid.
   - Unknown item `type` values, missing titles that cannot be derived from
     the URL, and over-long fields are skipped.

### Apply (one transaction, Merge)

7. Everything below runs inside one Drift transaction. Any failure rolls the
   whole transaction back: nothing is written.
8. Collections: matched to existing collections by lower-case name. A match
   reuses the existing collection id. New collections are inserted and counted
   in **collections created**. A file collection id that is already used by a
   different collection gets a new UUID.
9. Tags: matched to existing tags by lower-case name. New tags from the file's
   `tags` array are inserted and counted in **tags created**; tag names on
   items that are not in the library are also created and counted.
10. Items:
    - An item whose `id` already exists in the library is skipped and counted
      in **skipped duplicates**.
    - Import dedupes by item `id` only. Two items with the same URL are both
      kept (intentional duplicates survive export -> wipe -> import); there is
      no unique index on `items.normalizedUrl`.
    - A `collectionId` that does not match any collection in the file becomes
      unfiled (`null`).
    - `tagNames` are resolved to tag ids through the case-insensitive tag map.
    - Inserted items are counted in **items added**.
11. Result sheet shows: Items added, Duplicates skipped, Invalid records
    skipped, Collections created, Tags created. Live Drift streams update every
    screen.
12. Import mode is **Merge only**. A "Replace all" mode is not designed in the
    mockups and is not implemented (NEEDS DECISION).

## Delete all data

`DriftBackupRepository.deleteAllData()` deletes `item_tags`, `items`, `tags`,
`collections` and `search_history` in one transaction. Settings
(SharedPreferences) are not touched. The UI asks for a destructive confirm
that states the action cannot be undone and suggests exporting a backup first.
