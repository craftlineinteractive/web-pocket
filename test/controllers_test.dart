import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/app/providers/clock_provider.dart';
import 'package:webpocket/app/providers/database_provider.dart';
import 'package:webpocket/app/providers/repository_providers.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/domain/domain_exceptions.dart';
import 'package:webpocket/data/models/collection.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/models/new_item.dart';
import 'package:webpocket/data/models/saved_item.dart';
import 'package:webpocket/features/collections/providers/collection_actions_controller.dart';
import 'package:webpocket/features/collections/providers/collections_providers.dart';
import 'package:webpocket/features/library/providers/item_actions_controller.dart';
import 'package:webpocket/features/save/providers/save_item_controller.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 20, 10)),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  group('SaveItemController', () {
    test(
      'double submit creates one row and returns null for the second',
      () async {
        final SaveItemController controller = container.read(
          saveItemControllerProvider.notifier,
        );
        final Future<SavedItem?> first = controller.create(
          const NewItem(type: ItemType.note, title: 'Idea'),
        );
        // The second call runs while the first is still submitting.
        final SavedItem? second = await controller.create(
          const NewItem(type: ItemType.note, title: 'Duplicate tap'),
        );
        final SavedItem? created = await first;

        expect(second, isNull);
        expect(created, isNotNull);
        final List<SavedItem> rows = await container
            .read(itemRepositoryProvider)
            .watchAll()
            .first;
        expect(rows.map((i) => i.title), <String>['Idea']);
        expect(container.read(saveItemControllerProvider).isLoading, isFalse);
      },
    );

    test('streams emit after create and duplicate pre-check works', () async {
      final SaveItemController controller = container.read(
        saveItemControllerProvider.notifier,
      );
      final SavedItem created = (await controller.create(
        const NewItem(
          type: ItemType.article,
          title: 'Guide',
          url: 'https://example.com/guide',
        ),
      ))!;

      final List<SavedItem> live = await container
          .read(itemRepositoryProvider)
          .watchAll()
          .first;
      expect(live.single.id, created.id);

      final SavedItem? duplicate = await controller.findDuplicate(
        'https://example.com/guide?utm_source=x',
      );
      expect(duplicate?.id, created.id);

      final SavedItem? updated = await controller.update(
        ItemUpdate(
          id: created.id,
          title: 'Updated',
          url: 'https://example.com/guide',
          isFavorite: true,
        ),
      );
      expect(updated!.title, 'Updated');
      expect(updated.isFavorite, isTrue);
    });

    test('validation errors rethrow and set error state', () async {
      final SaveItemController controller = container.read(
        saveItemControllerProvider.notifier,
      );
      await expectLater(
        controller.create(const NewItem(type: ItemType.note, title: '')),
        throwsA(isA<ValidationException>()),
      );
      expect(container.read(saveItemControllerProvider).hasError, isTrue);
      expect(await db.select(db.items).get(), isEmpty);

      // A later valid submit is possible after an error.
      final SavedItem? created = await controller.create(
        const NewItem(type: ItemType.note, title: 'Idea'),
      );
      expect(created, isNotNull);
    });
  });

  group('CollectionActionsController', () {
    test('double submit creates one collection', () async {
      final CollectionActionsController controller = container.read(
        collectionActionsControllerProvider.notifier,
      );
      final Future<Collection?> first = controller.create('Reading', 'folder');
      final Collection? second = await controller.create('Other', 'folder');
      final Collection? created = await first;
      expect(second, isNull);
      expect(created, isNotNull);

      container.listen(collectionsProvider, (_, _) {});
      final live = await container.read(collectionsProvider.future);
      expect(live.map((s) => s.collection.name), <String>['Reading']);
    });

    test('duplicate name rethrows and delete keeps items unfiled', () async {
      final CollectionActionsController controller = container.read(
        collectionActionsControllerProvider.notifier,
      );
      final Collection col = (await controller.create('Reading', 'folder'))!;
      final SavedItem item = (await container
          .read(saveItemControllerProvider.notifier)
          .create(
            NewItem(type: ItemType.note, title: 'Idea', collectionId: col.id),
          ))!;

      await expectLater(
        controller.create('reading', 'folder'),
        throwsA(isA<DuplicateException>()),
      );

      await controller.delete(col.id);
      container.listen(collectionsProvider, (_, _) {});
      final summaries = await container.read(collectionsProvider.future);
      expect(summaries.where((s) => s.collection.id == col.id), isEmpty);
      final SavedItem? kept = await container
          .read(itemRepositoryProvider)
          .watchById(item.id)
          .first;
      expect(kept, isNotNull);
      expect(kept!.collectionId, isNull);
    });
  });

  group('ItemActionsController', () {
    test('favorite, move, tags and delete update the database', () async {
      final SavedItem created = (await container
          .read(saveItemControllerProvider.notifier)
          .create(const NewItem(type: ItemType.note, title: 'Idea')))!;
      final Collection col = (await container
          .read(collectionActionsControllerProvider.notifier)
          .create('Reading', 'folder'))!;
      final ItemActionsController actions = container.read(
        itemActionsControllerProvider.notifier,
      );
      final repo = container.read(itemRepositoryProvider);

      await actions.setFavorite(created.id, true);
      SavedItem? live = await repo.watchById(created.id).first;
      expect(live!.isFavorite, isTrue);

      await actions.moveToCollection(created.id, col.id);
      live = await repo.watchById(created.id).first;
      expect(live!.collectionName, 'Reading');

      await actions.setTags(created.id, <String>['Design', 'design']);
      live = await repo.watchById(created.id).first;
      expect(live!.tags.map((t) => t.name), <String>['Design']);

      await actions.removeFromCollection(created.id);
      live = await repo.watchById(created.id).first;
      expect(live!.collectionId, isNull);

      await actions.delete(created.id);
      expect(await repo.watchById(created.id).first, isNull);
      expect(await repo.watchAll().first, isEmpty);
    });
  });
}
