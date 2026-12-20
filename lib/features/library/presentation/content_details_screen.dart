import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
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
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/tag_editor_sheet.dart';
import '../../../core/utils/error_message.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/saved_item.dart';
import '../providers/item_actions_controller.dart';
import '../providers/library_providers.dart';
import 'widgets/content_more_info_card.dart';
import 'widgets/content_organization_card.dart';
import 'widgets/content_preview_card.dart';
import 'widgets/content_quick_actions.dart';

/// S05 - Content Details.
///
/// Reads one item (with its tags and collection name) from the database
/// through Riverpod. Save, favorite, tags, move, remove, delete and open
/// original are wired (C2). Share stays a TODO(C5) stub.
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
                  _ActionsRow(
                    item: item,
                    tabIndex: widget.tabIndex,
                    onOpen: () => openOriginalUrl(context, item.url),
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

class _ActionsRow extends StatelessWidget {
  const _ActionsRow({
    required this.item,
    required this.onOpen,
    required this.onFavorite,
    required this.onMore,
    this.tabIndex,
  });

  final SavedItem item;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  final void Function(BuildContext anchor) onMore;
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    final Widget openButton = PrimaryButton(
      label: ContentDetailsStrings.contentDetailsOpenOriginal,
      icon: AppIcons.openInNew,
      height: AppSpacing.compactButtonHeight,
      iconSize: 18,
      onPressed: onOpen,
    );
    final Widget shareButton = SecondaryButton(
      label: ContentDetailsStrings.contentDetailsShare,
      icon: AppIcons.share,
      height: AppSpacing.compactButtonHeight,
      // TODO(logic): open the system share sheet for this item.
      onPressed: () {},
    );
    final Widget favoriteButton = IconActionButton(
      icon: item.isFavorite ? AppIcons.star : AppIcons.starOutline,
      tooltip: ContentDetailsStrings.contentDetailsFavoriteTooltip,
      active: item.isFavorite,
      onPressed: onFavorite,
    );
    final Widget moreButton = Builder(
      builder: (BuildContext anchorContext) {
        return IconActionButton(
          icon: AppIcons.moreVert,
          tooltip: SharedStrings.itemActionsTooltip,
          onPressed: () => onMore(anchorContext),
        );
      },
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final bool stacked = constraints.maxWidth <= 320 || textScale > 1.1;
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              openButton,
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: <Widget>[
                  Expanded(child: shareButton),
                  const SizedBox(width: AppSpacing.xs),
                  favoriteButton,
                  const SizedBox(width: AppSpacing.xs),
                  moreButton,
                ],
              ),
            ],
          );
        }
        return Row(
          children: <Widget>[
            Expanded(child: openButton),
            const SizedBox(width: AppSpacing.xs),
            shareButton,
            const SizedBox(width: AppSpacing.xs),
            favoriteButton,
            const SizedBox(width: AppSpacing.xs),
            moreButton,
          ],
        );
      },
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
