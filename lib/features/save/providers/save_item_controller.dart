import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../data/models/new_item.dart';
import '../../../data/models/saved_item.dart';

/// Controller for S06 saves and edits. `state.isLoading` is the submitting
/// flag: a second call while a write runs is ignored, so a double tap can
/// never create two rows.
class SaveItemController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  /// Creates a new item. Returns `null` when a submit is already running or
  /// the write fails (the error is rethrown for UI mapping).
  Future<SavedItem?> create(NewItem item) async {
    if (state.isLoading) return null;
    state = const AsyncLoading<void>();
    try {
      final SavedItem created = await ref
          .read(itemRepositoryProvider)
          .create(item);
      state = const AsyncData<void>(null);
      return created;
    } catch (error, stack) {
      state = AsyncError<void>(error, stack);
      rethrow;
    }
  }

  /// Updates an existing item (edit mode).
  Future<SavedItem?> update(ItemUpdate update) async {
    if (state.isLoading) return null;
    state = const AsyncLoading<void>();
    try {
      final SavedItem saved = await ref
          .read(itemRepositoryProvider)
          .update(update);
      state = const AsyncData<void>(null);
      return saved;
    } catch (error, stack) {
      state = AsyncError<void>(error, stack);
      rethrow;
    }
  }

  /// Non-blocking duplicate pre-check by normalized URL.
  Future<SavedItem?> findDuplicate(String url) {
    return ref.read(itemRepositoryProvider).findByNormalizedUrl(url);
  }
}

final NotifierProvider<SaveItemController, AsyncValue<void>>
saveItemControllerProvider =
    NotifierProvider<SaveItemController, AsyncValue<void>>(
      SaveItemController.new,
    );
