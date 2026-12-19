import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/mappers/collection_mapper.dart';
import 'package:webpocket/data/mappers/item_mapper.dart';
import 'package:webpocket/data/mappers/tag_mapper.dart';
import 'package:webpocket/data/models/collection.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/models/saved_item.dart';
import 'package:webpocket/data/models/tag.dart';

void main() {
  test('parseItemType maps known names and falls back to custom', () {
    expect(parseItemType('website'), ItemType.website);
    expect(parseItemType('note'), ItemType.note);
    expect(parseItemType('unknown'), ItemType.custom);
  });

  test('mapItemRow maps every field and converts millis to UTC', () {
    const ItemRow row = ItemRow(
      id: 'item-1',
      type: 'video',
      title: 'Flutter Tutorial',
      url: 'https://video.example.com',
      source: 'Video Content',
      description: 'A walkthrough.',
      collectionId: 'col-1',
      isFavorite: true,
      createdAt: 0,
      updatedAt: 86400000,
      thumbnailKey: 'video',
    );
    const List<Tag> tags = <Tag>[Tag(id: 'tag-1', name: 'Flutter')];

    final SavedItem item = mapItemRow(
      row,
      collectionName: 'Watch Later',
      tags: tags,
    );

    expect(item.id, 'item-1');
    expect(item.type, ItemType.video);
    expect(item.title, 'Flutter Tutorial');
    expect(item.url, 'https://video.example.com');
    expect(item.source, 'Video Content');
    expect(item.description, 'A walkthrough.');
    expect(item.collectionId, 'col-1');
    expect(item.collectionName, 'Watch Later');
    expect(item.isFavorite, isTrue);
    expect(item.thumbnailKey, 'video');
    expect(item.tags, tags);
    expect(item.tagIds, <String>['tag-1']);
    expect(item.createdAt, DateTime.utc(1970, 1, 1));
    expect(item.updatedAt, DateTime.utc(1970, 1, 2));
    expect(item.createdAt.isUtc, isTrue);
  });

  test('mapItemRow defaults collection name and tags', () {
    const ItemRow row = ItemRow(
      id: 'item-2',
      type: 'not-a-type',
      title: 'Unknown',
      url: null,
      source: null,
      description: null,
      collectionId: null,
      isFavorite: false,
      createdAt: 1000,
      updatedAt: 1000,
      thumbnailKey: null,
    );

    final SavedItem item = mapItemRow(row);

    expect(item.type, ItemType.custom);
    expect(item.collectionName, isNull);
    expect(item.tags, isEmpty);
    expect(item.isFavorite, isFalse);
  });

  test('mapCollectionRow maps every field and converts millis to UTC', () {
    const CollectionRow row = CollectionRow(
      id: 'col-1',
      name: 'Reading List',
      iconKey: 'auto_stories',
      colorHex: '#112233',
      description: 'Articles and useful reads.',
      createdAt: 1000,
      updatedAt: 5000,
    );

    final Collection collection = mapCollectionRow(row);

    expect(collection.id, 'col-1');
    expect(collection.name, 'Reading List');
    expect(collection.iconKey, 'auto_stories');
    expect(collection.colorHex, '#112233');
    expect(collection.description, 'Articles and useful reads.');
    expect(collection.createdAt.millisecondsSinceEpoch, 1000);
    expect(collection.updatedAt.millisecondsSinceEpoch, 5000);
    expect(collection.updatedAt.isUtc, isTrue);
  });

  test('mapTagRow maps id and name', () {
    const TagRow row = TagRow(id: 'tag-1', name: 'Design', createdAt: 1);
    final Tag tag = mapTagRow(row);
    expect(tag.id, 'tag-1');
    expect(tag.name, 'Design');
  });
}
