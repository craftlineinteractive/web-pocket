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
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../data/models/saved_item.dart';
import '../providers/library_providers.dart';
import 'widgets/content_more_info_card.dart';
import 'widgets/content_organization_card.dart';
import 'widgets/content_preview_card.dart';
import 'widgets/content_quick_actions.dart';

/// S05 - Content Details.
///
/// Reads one item (with its tags and collection name) from the database
/// through Riverpod. "More Information" expands as purely visual state; every
/// non-navigation tap is a `TODO(logic)` stub.
class ContentDetailsScreen extends ConsumerStatefulWidget {
  const ContentDetailsScreen({required this.itemId, this.tabIndex, super.key});

  final String itemId;
  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<ContentDetailsScreen> createState() =>
      _ContentDetailsScreenState();
}

class _ContentDetailsScreenState extends ConsumerState<ContentDetailsScreen> {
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
                  _ActionsRow(item: item, tabIndex: widget.tabIndex),
                  const SizedBox(height: AppSpacing.md),
                  ContentOrganizationCard(
                    item: item,
                    tags: item.tags,
                    collectionName: item.collectionName,
                    // TODO(logic): open the collection picker for this item.
                    onCollectionTap: () {},
                    // TODO(logic): open the tag editor for this item.
                    onEditTagsTap: () {},
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ContentMoreInfoCard(item: item),
                  const SizedBox(height: AppSpacing.md),
                  ContentQuickActions(
                    // TODO(logic): delete this item after confirmation.
                    onDeleteTap: () {},
                  ),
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
  const _ActionsRow({required this.item, this.tabIndex});

  final SavedItem item;
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    final Widget openButton = PrimaryButton(
      label: ContentDetailsStrings.contentDetailsOpenOriginal,
      icon: AppIcons.openInNew,
      height: AppSpacing.compactButtonHeight,
      iconSize: 18,
      // TODO(logic): open item.url in the in-app browser or external app.
      onPressed: () {},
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
      // TODO(logic): toggle the favorite flag on this item.
      onPressed: () {},
    );
    final Widget moreButton = Builder(
      builder: (BuildContext anchorContext) {
        return IconActionButton(
          icon: AppIcons.moreVert,
          tooltip: SharedStrings.itemActionsTooltip,
          onPressed: () => ItemActionMenu.show(
            anchorContext,
            showRemoveFromCollection: item.collectionId != null,
          ),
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
