import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/navigation/app_navigator.dart';
import '../../app/providers/share_providers.dart';
import '../../data/models/saved_item.dart';
import '../../data/share/share_out_text.dart';
import '../../features/library/providers/item_actions_controller.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../utils/error_message.dart';
import '../utils/open_url.dart';
import 'app_feedback.dart';
import 'confirm_dialog.dart';
import 'item_action_menu_content.dart';

/// Anchored contextual popover menu for saved item actions (MOCKUP.md 4.16).
///
/// C2: Open Content, Edit Details, Remove from Collection (only when the item
/// has a collection), Add/Remove favorite (label follows state), Share
/// (system share sheet) and Delete (with confirmation) are wired.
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
    final ItemMenuAction? action = await showGeneralDialog<ItemMenuAction>(
      context: anchorContext,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(anchorContext)
          .modalBarrierDismissLabel,
      barrierColor: AppColors.transparent,
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (_, _, _) => ItemMenuOverlay(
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
    ItemMenuAction action,
    SavedItem item,
    ValueNotifier<int>? tabIndex,
    bool popOnDelete,
  ) async {
    final ItemActionsController controller = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(itemActionsControllerProvider.notifier);
    switch (action) {
      case ItemMenuAction.open:
        await openOriginalUrl(context, item.url);
      case ItemMenuAction.edit:
        await AppNavigator.openEditItem(context, item.id, tabIndex: tabIndex);
      case ItemMenuAction.removeFromCollection:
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
      case ItemMenuAction.toggleFavorite:
        try {
          await controller.setFavorite(item.id, !item.isFavorite);
        } catch (error) {
          if (context.mounted) {
            AppFeedback.show(context, messageForError(error));
          }
        }
      case ItemMenuAction.share:
        try {
          await ProviderScope.containerOf(
            context,
            listen: false,
          ).read(shareOutGatewayProvider).shareText(
            text: buildItemShareText(item),
            subject: buildItemShareSubject(item),
          );
        } catch (_) {
          if (context.mounted) {
            AppFeedback.show(context, ShareStrings.shareFailedMessage);
          }
        }
      case ItemMenuAction.delete:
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
    return ItemActionMenuContent(item: item);
  }
}
