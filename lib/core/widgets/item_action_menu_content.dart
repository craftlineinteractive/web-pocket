import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../../data/models/saved_item.dart';

/// Menu actions shared by the item action menu.
enum ItemMenuAction {
  open,
  edit,
  removeFromCollection,
  toggleFavorite,
  share,
  delete,
}

/// Positioned popover shell for the item action menu.
class ItemMenuOverlay extends StatelessWidget {
  const ItemMenuOverlay({
    required this.anchorRect,
    required this.child,
    super.key,
  });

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

/// Visual menu body with rows for the supplied item state.
class ItemActionMenuContent extends StatelessWidget {
  const ItemActionMenuContent({required this.item, super.key});

  final SavedItem item;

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
                ItemMenuRow(
                  icon: AppIcons.openInNew,
                  label: ItemActionStrings.itemActionOpen,
                  action: ItemMenuAction.open,
                ),
              ItemMenuRow(
                icon: AppIcons.edit,
                label: ItemActionStrings.itemActionEdit,
                action: ItemMenuAction.edit,
              ),
              if (item.collectionId != null)
                ItemMenuRow(
                  icon: AppIcons.folderDelete,
                  label: ItemActionStrings.itemActionRemoveFromCollection,
                  action: ItemMenuAction.removeFromCollection,
                ),
              ItemMenuRow(
                icon: item.isFavorite ? AppIcons.star : AppIcons.starOutline,
                label: item.isFavorite
                    ? ItemActionStrings.itemActionRemoveFavorite
                    : ItemActionStrings.itemActionAddFavorite,
                action: ItemMenuAction.toggleFavorite,
              ),
              ItemMenuRow(
                icon: AppIcons.share,
                label: ItemActionStrings.itemActionShare,
                action: ItemMenuAction.share,
              ),
              Divider(
                height: AppSpacing.hairline,
                thickness: AppSpacing.dividerThickness,
                color: c.divider,
              ),
              ItemMenuRow(
                icon: AppIcons.deleteOutline,
                label: ItemActionStrings.itemActionDelete,
                destructive: true,
                action: ItemMenuAction.delete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ItemMenuRow extends StatelessWidget {
  const ItemMenuRow({
    required this.icon,
    required this.label,
    required this.action,
    this.destructive = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final ItemMenuAction action;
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
