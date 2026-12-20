import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../data/models/item_type.dart';

/// INVENTED (C2): minimal content-type picker used by S06 for Link items.
///
/// The detected type is only a preselection; the user can pick another type
/// from the list defined in MOCKUP.md (Website, Social, Video, Image,
/// Article, Other/Custom).
class ContentTypePickerSheet extends StatelessWidget {
  const ContentTypePickerSheet({required this.selected, super.key});

  final ItemType selected;

  static const List<ItemType> options = <ItemType>[
    ItemType.website,
    ItemType.social,
    ItemType.video,
    ItemType.image,
    ItemType.article,
    ItemType.custom,
  ];

  static Future<ItemType?> show(BuildContext context, ItemType selected) {
    return showModalBottomSheet<ItemType>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ContentTypePickerSheet(selected: selected),
    );
  }

  static String labelFor(ItemType type) {
    switch (type) {
      case ItemType.website:
        return SharedStrings.typeWebsite;
      case ItemType.social:
        return SharedStrings.typeSocial;
      case ItemType.video:
        return SharedStrings.typeVideo;
      case ItemType.image:
        return SharedStrings.typeImageSingular;
      case ItemType.article:
        return SharedStrings.typeArticle;
      case ItemType.note:
        return SharedStrings.typeNote;
      case ItemType.custom:
        return SharedStrings.typeCustom;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return AppBottomSheet(
      title: SaveStrings.saveTypePickerTitle,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final ItemType type in options)
              Semantics(
                button: true,
                selected: type == selected,
                label: labelFor(type),
                child: Material(
                  color: type == selected
                      ? c.primaryContainer
                      : AppColors.transparent,
                  borderRadius: AppRadii.cardRadius,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(type),
                    borderRadius: AppRadii.cardRadius,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTapTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              AppIcons.forItemType(type),
                              size: 20,
                              color: c.primary,
                            ),
                            const SizedBox(width: AppSpacing.x10),
                            Expanded(
                              child: Text(
                                labelFor(type),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.labelMediumStrong.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            if (type == selected)
                              Icon(AppIcons.check, size: 18, color: c.primary),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
