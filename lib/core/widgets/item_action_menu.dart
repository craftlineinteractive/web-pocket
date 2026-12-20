import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/navigation/app_navigator.dart';
import '../../data/models/saved_item.dart';
import '../../features/library/providers/item_actions_controller.dart';
import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/error_message.dart';
import '../utils/open_url.dart';
import 'app_feedback.dart';
import 'confirm_dialog.dart';

enum _MenuAction {
  open,
  edit,
  removeFromCollection,
  toggleFavorite,
  share,
  delete,
}

/// Anchored contextual popover menu for saved item actions (MOCKUP.md 4.16).
///
/// C2: Open Content, Edit Details, Remove from Collection (only when the item
/// has a collection), Add/Remove favorite (label follows state) and Delete
/// (with confirmation) are wired. Share stays a TODO(C5) stub.
class ItemActionMenu extends StatelessWidget {
  const ItemActionMenu({required this.item, super.key});

  final SavedItem item;

  static Future<void> show(
    BuildContext anchorContext, {
    required SavedItem item,
    ValueNotifier<int>? tabIndex,
    bool popOnDelete = false,
  }) async {
    final RenderBox? box = anchorContext.findRenderObject() as RenderBox?;
    final OverlayState? overlay = Overlay.maybeOf(anchorContext);
    Rect anchorRect = Rect.zero;
    if (box != null && overlay != null) {
      final RenderBox overlayBox =
          overlay.context.findRenderObject()! as RenderBox;
      anchorRect =
          box.localToGlobal(Offset.zero, ancestor: overlayBox) & box.size;
    }
    final _MenuAction? action = await showGeneralDialog<_MenuAction>(
      context: anchorContext,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(anchorContext)
          .modalBarrierDismissLabel,
      barrierColor: AppColors.transparent,
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (_, _, _) => _AnchoredMenuOverlay(
        anchorRect: anchorRect,
        child: ItemActionMenu(item: item),
      ),
      transitionBuilder: (_, Animation<double> animation, _, Widget child) {
        final Animation<double> curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            alignment: Alignment.topRight,
            child: child,
          ),
        );
      },
    );
    if (action == null || !anchorContext.mounted) return;
    await _handle(anchorContext, action, item, tabIndex, popOnDelete);
  }

  static Future<void> _handle(
    BuildContext context,
    _MenuAction action,
    SavedItem item,
    ValueNotifier<int>? tabIndex,
    bool popOnDelete,
  ) async {
    final ItemActionsController controller = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(itemActionsControllerProvider.notifier);
    switch (action) {
      case _MenuAction.open:
        await openOriginalUrl(context, item.url);
      case _MenuAction.edit:
        await AppNavigator.openEditItem(context, item.id, tabIndex: tabIndex);
      case _MenuAction.removeFromCollection:
        try {
          await controller.removeFromCollection(item.id);
          if (context.mounted) {
            AppFeedback.show(context, ItemActionStrings.itemRemovedMessage);
          }
        } catch (error) {
          if (context.mounted) {
            AppFeedback.show(context, messageForError(error));
          }
        }
      case _MenuAction.toggleFavorite:
        try {
          await controller.setFavorite(item.id, !item.isFavorite);
        } catch (error) {
          if (context.mounted) {
            AppFeedback.show(context, messageForError(error));
          }
        }
      case _MenuAction.share:
        // TODO(logic): open system share sheet for item (C5).
        break;
      case _MenuAction.delete:
        final bool confirmed = await ConfirmDialog.show(
          context,
          title: ItemActionStrings.itemDeleteTitle,
          message: ItemActionStrings.itemDeleteBody,
          confirmLabel: ItemActionStrings.itemActionDelete,
        );
        if (!confirmed || !context.mounted) return;
        try {
          await controller.delete(item.id);
          if (!context.mounted) return;
          AppFeedback.show(context, ItemActionStrings.itemDeletedMessage);
          if (popOnDelete) Navigator.of(context).maybePop();
        } catch (error) {
          if (context.mounted) {
            AppFeedback.show(context, messageForError(error));
          }
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: AppSpacing.menuWidth,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.cardRadius,
        boxShadow: dark ? AppElevation.menuDark : AppElevation.menu,
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: AppRadii.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: ClipRRect(
          borderRadius: AppRadii.cardRadius,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x14,
                  AppSpacing.x10,
                  AppSpacing.x14,
                  AppSpacing.xs,
                ),
                child: Text(
                  ItemActionStrings.itemOptionsHeader,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.overlineBadge.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
              Divider(
                height: AppSpacing.hairline,
                thickness: AppSpacing.dividerThickness,
                color: c.divider,
              ),
              if (item.url != null)
                _MenuRow(
                  icon: AppIcons.openInNew,
                  label: ItemActionStrings.itemActionOpen,
                  action: _MenuAction.open,
                ),
              _MenuRow(
                icon: AppIcons.edit,
                label: ItemActionStrings.itemActionEdit,
                action: _MenuAction.edit,
              ),
              if (item.collectionId != null)
                _MenuRow(
                  icon: AppIcons.folderDelete,
                  label: ItemActionStrings.itemActionRemoveFromCollection,
                  action: _MenuAction.removeFromCollection,
                ),
              _MenuRow(
                icon: item.isFavorite ? AppIcons.star : AppIcons.starOutline,
                label: item.isFavorite
                    ? ItemActionStrings.itemActionRemoveFavorite
                    : ItemActionStrings.itemActionAddFavorite,
                action: _MenuAction.toggleFavorite,
              ),
              _MenuRow(
                icon: AppIcons.share,
                label: ItemActionStrings.itemActionShare,
                action: _MenuAction.share,
              ),
              Divider(
                height: AppSpacing.hairline,
                thickness: AppSpacing.dividerThickness,
                color: c.divider,
              ),
              _MenuRow(
                icon: AppIcons.deleteOutline,
                label: ItemActionStrings.itemActionDelete,
                destructive: true,
                action: _MenuAction.delete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnchoredMenuOverlay extends StatelessWidget {
  const _AnchoredMenuOverlay({required this.anchorRect, required this.child});

  final Rect anchorRect;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    const double menuWidth = 224;
    const double estimatedMaxHeight = 340;
    const double edgeMargin = 12;

    final double minX = padding.left + edgeMargin;
    final double maxX = (screen.width - padding.right - edgeMargin - menuWidth)
        .clamp(minX, double.infinity);
    final double left = anchorRect == Rect.zero
        ? maxX
        : (anchorRect.right - menuWidth).clamp(minX, maxX);

    final double minY = padding.top + edgeMargin;
    final double availableBelow =
        screen.height - padding.bottom - edgeMargin - anchorRect.bottom;
    final double top = anchorRect == Rect.zero
        ? minY + 56
        : availableBelow >= estimatedMaxHeight
        ? anchorRect.bottom + 6
        : (anchorRect.top - estimatedMaxHeight - 6).clamp(
            minY,
            (screen.height - padding.bottom - edgeMargin - 200).clamp(
              minY,
              double.infinity,
            ),
          );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => Navigator.of(context).pop(),
      child: Stack(
        children: <Widget>[
          Positioned(
            left: left,
            top: top,
            child: GestureDetector(
              onTap: () {},
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      screen.height - padding.vertical - (edgeMargin * 2),
                ),
                child: SingleChildScrollView(child: child),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.action,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final _MenuAction action;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color foreground = destructive ? c.error : c.textPrimary;
    final Color iconColor = destructive ? c.error : c.textSecondary;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(action),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x14,
              vertical: AppSpacing.x10,
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: AppSpacing.x10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelSm.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
