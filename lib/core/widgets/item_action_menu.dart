import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Anchored contextual popover menu for saved item actions (MOCKUP.md 4.16).
///
/// Opens from a `more_vert` button, clamps within the viewport, and dismisses
/// on scrim tap or action selection. All actions are visual-only placeholders in
/// the UI-only phase.
class ItemActionMenu extends StatelessWidget {
  const ItemActionMenu({this.showRemoveFromCollection = true, super.key});

  final bool showRemoveFromCollection;

  /// Shows [ItemActionMenu] anchored near [anchorContext].
  static Future<void> show(
    BuildContext anchorContext, {
    bool showRemoveFromCollection = true,
  }) {
    final RenderBox? box = anchorContext.findRenderObject() as RenderBox?;
    final OverlayState? overlay = Overlay.maybeOf(anchorContext);
    Rect anchorRect = Rect.zero;
    if (box != null && overlay != null) {
      final RenderBox overlayBox =
          overlay.context.findRenderObject()! as RenderBox;
      final Offset topLeft = box.localToGlobal(
        Offset.zero,
        ancestor: overlayBox,
      );
      anchorRect = topLeft & box.size;
    }

    return showGeneralDialog<void>(
      context: anchorContext,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(anchorContext)
          .modalBarrierDismissLabel,
      barrierColor: AppColors.transparent,
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (BuildContext dialogContext, _, _) {
        return _AnchoredMenuOverlay(
          anchorRect: anchorRect,
          child: ItemActionMenu(
            showRemoveFromCollection: showRemoveFromCollection,
          ),
        );
      },
      transitionBuilder:
          (BuildContext context, Animation<double> animation, _, Widget child) {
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
              _MenuRow(
                icon: AppIcons.openInNew,
                label: ItemActionStrings.itemActionOpen,
                onTap: () {
                  Navigator.of(context).pop();
                  // TODO(logic): open item content / external URL.
                },
              ),
              _MenuRow(
                icon: AppIcons.edit,
                label: ItemActionStrings.itemActionEdit,
                onTap: () {
                  Navigator.of(context).pop();
                  // TODO(logic): open item edit flow.
                },
              ),
              if (showRemoveFromCollection)
                _MenuRow(
                  icon: AppIcons.folderDelete,
                  label: ItemActionStrings.itemActionRemoveFromCollection,
                  onTap: () {
                    Navigator.of(context).pop();
                    // TODO(logic): remove item from current collection.
                  },
                ),
              _MenuRow(
                icon: AppIcons.starOutline,
                label: ItemActionStrings.itemActionAddFavorite,
                onTap: () {
                  Navigator.of(context).pop();
                  // TODO(logic): toggle favorite flag on item.
                },
              ),
              _MenuRow(
                icon: AppIcons.share,
                label: ItemActionStrings.itemActionShare,
                onTap: () {
                  Navigator.of(context).pop();
                  // TODO(logic): open system share sheet for item.
                },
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
                onTap: () {
                  Navigator.of(context).pop();
                  // TODO(logic): delete item after confirmation.
                },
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
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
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
        onTap: onTap,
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
