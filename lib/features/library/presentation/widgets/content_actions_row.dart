import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../data/models/saved_item.dart';

/// S05 action row: Open Original, Share, favorite and more.
class ContentActionsRow extends StatelessWidget {
  const ContentActionsRow({
    required this.item,
    required this.onOpen,
    required this.onFavorite,
    required this.onMore,
    super.key,
  });

  final SavedItem item;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  final void Function(BuildContext anchor) onMore;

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
