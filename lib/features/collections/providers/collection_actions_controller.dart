import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../data/models/collection.dart';

/// Controller for collection writes (create, update, delete).
/// `state.isLoading` is the submitting flag and blocks a second submit.
class CollectionActionsController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  Future<Collection?> create(
    String name,
    String iconKey, {
    String? description,
  }) async {
    if (state.isLoading) return null;
    state = const AsyncLoading<void>();
    try {
      final Collection created = await ref
          .read(collectionRepositoryProvider)
          .create(name, iconKey, description: description);
      state = const AsyncData<void>(null);
      return created;
    } catch (error, stack) {
      state = AsyncError<void>(error, stack);
      rethrow;
    }
  }

  Future<Collection?> update(
    String id, {
    required String name,
    required String iconKey,
    String? description,
  }) async {
    if (state.isLoading) return null;
    state = const AsyncLoading<void>();
    try {
      final Collection saved = await ref
          .read(collectionRepositoryProvider)
          .update(
            id,
            name: name,
            iconKey: iconKey,
            description: description,
          );
      state = const AsyncData<void>(null);
      return saved;
    } catch (error, stack) {
      state = AsyncError<void>(error, stack);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    if (state.isLoading) return;
    state = const AsyncLoading<void>();
    try {
      await ref.read(collectionRepositoryProvider).delete(id);
      state = const AsyncData<void>(null);
    } catch (error, stack) {
      state = AsyncError<void>(error, stack);
      rethrow;
    }
  }
}

final NotifierProvider<CollectionActionsController, AsyncValue<void>>
collectionActionsControllerProvider =
    NotifierProvider<CollectionActionsController, AsyncValue<void>>(
      CollectionActionsController.new,
    );
