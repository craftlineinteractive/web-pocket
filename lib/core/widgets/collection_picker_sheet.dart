import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/collection_summary.dart';
import '../../features/collections/providers/collections_providers.dart';
import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/plural.dart';
import 'app_bottom_sheet.dart';

/// Result of [CollectionPickerSheet.show].
class CollectionPickResult {
  const CollectionPickResult.pick(this.collectionId) : createNew = false;
  const CollectionPickResult.createNew()
    : collectionId = null,
      createNew = true;

  final String? collectionId;
  final bool createNew;
}

/// INVENTED (C2): collection picker sheet. Lists "No collection", every
/// collection (icon, name, derived count) and a "Create collection" row that
/// returns [CollectionPickResult.createNew] so the caller can open S08.
class CollectionPickerSheet extends ConsumerWidget {
  const CollectionPickerSheet({this.selectedId, super.key});

  final String? selectedId;

  static Future<CollectionPickResult?> show(
    BuildContext context, {
    String? selectedId,
  }) {
    return showModalBottomSheet<CollectionPickResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CollectionPickerSheet(selectedId: selectedId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CollectionSummary>> async = ref.watch(
      collectionsProvider,
    );
    final AppColors c = context.colors;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.65;
    final List<CollectionSummary> items = async.asData?.value ?? const [];

    return AppBottomSheet(
      title: CollectionsStrings.collectionsPickerTitle,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _PickerRow(
                icon: AppIcons.folderOff,
                label: CollectionsStrings.collectionsPickerNoCollection,
                subtitle: null,
                selected: selectedId == null,
                onTap: () =>
                    Navigator.of(context)
                        .pop(const CollectionPickResult.pick(null)),
              ),
              for (final CollectionSummary summary in items)
                _PickerRow(
                  icon: AppIcons.forCollection(summary.collection.iconKey),
                  label: summary.collection.name,
                  subtitle: pluralCount(
                    summary.itemCount,
                    SaveStrings.saveItemSavedSuffix,
                    SaveStrings.saveItemsSavedSuffix,
                  ),
                  selected: selectedId == summary.collection.id,
                  onTap: () => Navigator.of(context)
                      .pop(CollectionPickResult.pick(summary.collection.id)),
                ),
              const SizedBox(height: AppSpacing.xs),
              TextButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .pop(const CollectionPickResult.createNew()),
                style: TextButton.styleFrom(
                  foregroundColor: c.primary,
                  minimumSize: const Size(0, AppSpacing.minTapTarget),
                  alignment: Alignment.centerLeft,
                ),
                icon: const Icon(AppIcons.add, size: 18),
                label: Text(
                  CollectionsStrings.createCollectionTitle,
                  style: context.text.bodySm.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? c.primaryContainer : AppColors.transparent,
        borderRadius: AppRadii.cardRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.cardRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTapTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.x6,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: AppSpacing.pickerIconTileSize,
                    height: AppSpacing.pickerIconTileSize,
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: AppRadii.chipRadius,
                      border: appBorder(c.border),
                    ),
                    child: Icon(icon, size: 18, color: c.primary),
                  ),
                  const SizedBox(width: AppSpacing.x10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMediumStrong.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.meta.copyWith(
                              color: c.textTertiary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected)
                    Icon(AppIcons.check, size: 18, color: c.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
