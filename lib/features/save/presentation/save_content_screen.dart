import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_back_header.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../data/models/saved_item.dart';
import '../../library/providers/library_providers.dart';
import '../../share/providers/share_in_session.dart';
import 'save_form.dart';

/// S06 - Save Content (create) and INVENTED edit mode (prefilled form).
///
/// Data comes from the local database through Riverpod providers; writes go
/// through [SaveItemController]. The type selector is only shown in create
/// mode because the type cannot change after creation.
class SaveContentScreen extends ConsumerWidget {
  const SaveContentScreen({
    this.preselectedCollectionId,
    this.itemId,
    this.tabIndex,
    this.shareIn,
    super.key,
  });

  final String? preselectedCollectionId;
  final String? itemId;
  final ValueNotifier<int>? tabIndex;
  final ShareInSession? shareIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (itemId == null) {
      return SaveForm(
        preselectedCollectionId: shareIn == null
            ? preselectedCollectionId
            : null,
        shareIn: shareIn,
        tabIndex: tabIndex,
      );
    }
    final AsyncValue<SavedItem?> itemAsync = ref.watch(
      itemByIdProvider(itemId!),
    );
    if (itemAsync.hasError) {
      return const Scaffold(body: AppErrorView());
    }
    if (!itemAsync.hasValue) {
      return const Scaffold(body: AppLoadingView());
    }
    final SavedItem? item = itemAsync.requireValue;
    if (item == null) {
      return Scaffold(
        body: Column(
          children: <Widget>[
            AppBackHeader(
              title: SaveStrings.saveEditTitle,
              subtitle: SaveStrings.saveEditSubtitle,
              largeTitle: false,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    ValidationStrings.notFound,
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
    return SaveForm(
      key: ValueKey<String>(item.id),
      initialItem: item,
      tabIndex: tabIndex,
    );
  }
}
