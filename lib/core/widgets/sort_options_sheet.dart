import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_bottom_sheet.dart';

/// One choice in a [SortOptionsSheet].
class SortChoice<T> {
  const SortChoice({required this.value, required this.label});

  final T value;
  final String label;
}

/// INVENTED (C3): minimal sort picker sheet used by S02, S03 and S04.
///
/// Reuses the bottom-sheet shell and row styling of the C2 options sheet.
/// Tapping a row resolves with its value; dismissing resolves with `null`.
class SortOptionsSheet<T> extends StatelessWidget {
  const SortOptionsSheet({
    required this.choices,
    required this.selected,
    this.title = SharedStrings.sortSheetTitle,
    super.key,
  });

  final List<SortChoice<T>> choices;
  final T selected;

  /// Sheet title; defaults to the sort sheet title.
  final String title;

  static Future<T?> show<T>(
    BuildContext context, {
    required List<SortChoice<T>> choices,
    required T selected,
    String title = SharedStrings.sortSheetTitle,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          SortOptionsSheet<T>(choices: choices, selected: selected, title: title),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final SortChoice<T> choice in choices)
            _SortRow(
              label: choice.label,
              selected: choice.value == selected,
              onTap: () => Navigator.of(context).pop(choice.value),
            ),
        ],
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Semantics(
      button: true,
      selected: selected,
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
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMediumStrong.copyWith(
                      color: selected ? c.primary : c.textPrimary,
                    ),
                  ),
                ),
                if (selected) Icon(AppIcons.check, size: 20, color: c.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
