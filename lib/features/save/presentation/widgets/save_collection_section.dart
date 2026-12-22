import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/plural.dart';

/// S06 "Save To Collection" picker row + "+ Create Collection" action.
///
/// The row shows the preselected collection (visual only) and its derived
/// item count. With no preselection it shows the empty state ("Select a
/// collection" / "No collection selected"). "Create Collection" opens the S08
/// bottom sheet.
class SaveCollectionSection extends StatelessWidget {
  const SaveCollectionSection({
    required this.collectionName,
    required this.itemCount,
    required this.onPickerTap,
    required this.onCreateCollectionTap,
    super.key,
  });

  final String? collectionName;
  final int itemCount;
  final VoidCallback onPickerTap;
  final VoidCallback onCreateCollectionTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          SaveStrings.saveToCollection,
          style: context.text.fieldLabel.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          button: true,
          label: collectionName ?? SaveStrings.saveCollectionEmptyTitle,
          child: Material(
            color: c.surfaceAlt,
            borderRadius: AppRadii.inputRadius,
            child: InkWell(
              onTap: onPickerTap,
              borderRadius: AppRadii.inputRadius,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.tallFieldHeight,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x14,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(borderRadius: AppRadii.inputRadius),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: AppSpacing.pickerIconTileSize,
                      height: AppSpacing.pickerIconTileSize,
                      decoration: BoxDecoration(
                        color: c.primaryContainer,
                        borderRadius: AppRadii.chipRadius,
                        border: appBorder(c.border),
                      ),
                      child: Icon(AppIcons.folder, size: 18, color: c.primary),
                    ),
                    const SizedBox(width: AppSpacing.x10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            collectionName ??
                                SaveStrings.saveCollectionEmptyTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelMediumStrong.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x2),
                          Text(
                            collectionName == null
                                ? SaveStrings.saveCollectionEmptySubtitle
                                : pluralCount(
                                    itemCount,
                                    SaveStrings.saveItemSavedSuffix,
                                    SaveStrings.saveItemsSavedSuffix,
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.meta.copyWith(
                              color: c.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(AppIcons.unfoldMore, size: 20, color: c.textTertiary),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        TextButton.icon(
          onPressed: onCreateCollectionTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTapTarget, 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            foregroundColor: c.primary,
          ),
          icon: const Icon(AppIcons.add, size: 15),
          label: Text(
            SaveStrings.saveCreateCollection,
            style: context.text.bodySm.copyWith(
              color: c.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
