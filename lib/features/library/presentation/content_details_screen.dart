import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../app/providers/share_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_back_header.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/collection_picker_sheet.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/tag_editor_sheet.dart';
import '../../../core/utils/error_message.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/share/share_out_gateway.dart';
import '../../../data/share/share_out_text.dart';
import '../providers/item_actions_controller.dart';
import '../providers/library_providers.dart';
import 'widgets/content_actions_row.dart';
import 'widgets/content_more_info_card.dart';
import 'widgets/content_organization_card.dart';
import 'widgets/content_preview_card.dart';
import 'widgets/content_quick_actions.dart';

/// S05 - Content Details.
///
/// Reads one item (with its tags and collection name) from the database
/// through Riverpod. Save, favorite, tags, move, remove, delete and open
/// original are wired (C2) and Share uses the system share sheet (C5).
class ContentDetailsScreen extends ConsumerStatefulWidget {
  const ContentDetailsScreen({required this.itemId, this.tabIndex, super.key});

  final String itemId;
  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<ContentDetailsScreen> createState() =>
      _ContentDetailsScreenState();
}

class _ContentDetailsScreenState extends ConsumerState<ContentDetailsScreen> {
  ItemActionsController get _actions =>
      ref.read(itemActionsControllerProvider.notifier);

  Future<void> _run(Future<void> Function() action, String? message) async {
    try {
      await action();
      if (message != null && mounted) AppFeedback.show(context, message);
    } catch (error) {
      if (mounted) AppFeedback.show(context, messageForError(error));
    }
  }

  Future<void> _toggleFavorite(SavedItem item) =>
      _run(() => _actions.setFavorite(item.id, !item.isFavorite), null);

  Future<void> _shareItem(SavedItem item) async {
    final ShareOutGateway gateway = ref.read(shareOutGatewayProvider);
    try {
      await gateway.shareText(
        text: buildItemShareText(item),
        subject: buildItemShareSubject(item),
      );
    } catch (_) {
      if (mounted) AppFeedback.show(context, ShareStrings.shareFailedMessage);
    }
  }

  Future<void> _pickCollection(SavedItem item) async {
    final CollectionPickResult? result = await CollectionPickerSheet.show(
      context,
      selectedId: item.collectionId,
    );
    if (result == null || !mounted) return;
    if (result.createNew) {
      final Collection? created = await AppNavigator.showCreateCollectionSheet(
        context,
      );
      if (created == null || !mounted) return;
      await _run(
        () => _actions.moveToCollection(item.id, created.id),
        ItemActionStrings.itemMovedMessage,
      );
      return;
    }
    final String? target = result.collectionId;
    await _run(
      () => _actions.moveToCollection(item.id, target),
      target == null
          ? ItemActionStrings.itemRemovedMessage
          : ItemActionStrings.itemMovedMessage,
    );
  }

  Future<void> _editTags(SavedItem item) async {
    final List<String>? result = await TagEditorSheet.show(
      context,
      initialTags: item.tags.map((tag) => tag.name).toList(growable: false),
    );
    if (result == null || !mounted) return;
    await _run(
      () => _actions.setTags(item.id, result),
      ItemActionStrings.itemTagsSavedMessage,
    );
  }

  Future<void> _delete(SavedItem item) async {
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: ItemActionStrings.itemDeleteTitle,
      message: ItemActionStrings.itemDeleteBody,
      confirmLabel: ItemActionStrings.itemActionDelete,
    );
    if (!confirmed || !mounted) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      await _actions.delete(item.id);
      if (!mounted) return;
      navigator.pop();
      AppFeedback.showOn(
        messenger,
        context,
        ItemActionStrings.itemDeletedMessage,
      );
    } catch (error) {
      if (mounted) AppFeedback.show(context, messageForError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<SavedItem?> itemAsync = ref.watch(
      itemByIdProvider(widget.itemId),
    );

    if (itemAsync.hasError) {
      return const Scaffold(body: AppErrorView());
    }
    if (!itemAsync.hasValue) {
      return const Scaffold(body: AppLoadingView());
    }

    final SavedItem? item = itemAsync.requireValue;
    if (item == null) {
      return _NotFound(onProTap: () => AppNavigator.openSubscription(context));
    }

    return Scaffold(
      body: Column(
        children: <Widget>[
          AppBackHeader(
            title: ContentDetailsStrings.contentDetailsTitle,
            subtitle: ContentDetailsStrings.contentDetailsSubtitle,
            largeTitle: false,
            onProTap: () => AppNavigator.openSubscription(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.md,
                AppSpacing.screenPadding,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ContentPreviewCard(item: item),
                  const SizedBox(height: AppSpacing.md),
                  ContentActionsRow(
                    item: item,
                    onOpen: () => openOriginalUrl(context, item.url),
                    onShare: () => _shareItem(item),
                    onFavorite: () => _toggleFavorite(item),
                    onMore: (BuildContext anchor) => ItemActionMenu.show(
                      anchor,
                      item: item,
                      tabIndex: widget.tabIndex,
                      popOnDelete: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ContentOrganizationCard(
                    item: item,
                    tags: item.tags,
                    collectionName: item.collectionName,
                    onCollectionTap: () => _pickCollection(item),
                    onEditTagsTap: () => _editTags(item),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ContentMoreInfoCard(item: item),
                  const SizedBox(height: AppSpacing.md),
                  ContentQuickActions(onDeleteTap: () => _delete(item)),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: AppNavigator.savedTab,
        onSelected: (int index) =>
            AppNavigator.switchTab(context, widget.tabIndex, index),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onProTap});

  final VoidCallback onProTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          AppBackHeader(
            title: ContentDetailsStrings.contentDetailsTitle,
            largeTitle: false,
            onProTap: onProTap,
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  ContentDetailsStrings.contentDetailsNotFound,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMd.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
