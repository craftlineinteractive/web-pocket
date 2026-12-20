import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/navigation/app_navigator.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../data/models/collection.dart';
import '../../providers/collection_actions_controller.dart';

/// INVENTED (C2): minimal collection options sheet (Edit / Delete) used by
/// the S03 card overflow and the S04 cover overflow.
class CollectionOptionsSheet extends ConsumerWidget {
  const CollectionOptionsSheet({required this.collection, super.key});

  final Collection collection;

  static Future<bool?> show(BuildContext context, Collection collection) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CollectionOptionsSheet(collection: collection),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    Navigator.of(context).pop(false);
    await AppNavigator.showCreateCollectionSheet(
      context,
      collection: collection,
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: CollectionsStrings.collectionsDeleteTitle,
      message: CollectionsStrings.collectionsDeleteBody,
      confirmLabel: CollectionsStrings.collectionsDeleteConfirm,
    );
    if (!confirmed || !context.mounted) return;
    final controller = ref.read(collectionActionsControllerProvider.notifier);
    if (ref.read(collectionActionsControllerProvider).isLoading) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      await controller.delete(collection.id);
      if (!context.mounted) return;
      navigator.pop(true);
      AppFeedback.showOn(
        messenger,
        context,
        CollectionsStrings.collectionsDeletedMessage,
      );
    } catch (error) {
      if (context.mounted) AppFeedback.show(context, messageForError(error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool submitting = ref.watch(
      collectionActionsControllerProvider.select((state) => state.isLoading),
    );
    return AppBottomSheet(
      title: collection.name,
      subtitle: CollectionsStrings.collectionsOptionsHeader,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _OptionRow(
            icon: AppIcons.edit,
            label: CollectionsStrings.collectionsOptionsEdit,
            onTap: submitting ? null : () => _edit(context, ref),
          ),
          _OptionRow(
            icon: AppIcons.folderDelete,
            label: CollectionsStrings.collectionsOptionsDelete,
            destructive: true,
            onTap: submitting ? null : () => _delete(context, ref),
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color fg = destructive ? c.error : c.textPrimary;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.x10,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  icon,
                  size: 20,
                  color: destructive ? c.error : c.textSecondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMediumStrong.copyWith(color: fg),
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
