import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../core/widgets/type_badge.dart';
import '../../../../data/models/item_type.dart';
import '../../../../data/models/tag.dart';

/// INVENTED (C3): recent searches and suggestions shown while the query is
/// empty. Suggestions come from real top tags (SQL usage count) and item type
/// counts (SQL GROUP BY). Tapping a recent query runs and re-records it;
/// tapping a suggestion runs it without touching history.
class SearchInitialState extends StatelessWidget {
  const SearchInitialState({
    required this.recent,
    required this.topTags,
    required this.typeCounts,
    required this.onOpenQuery,
    required this.onTypeSelected,
    required this.onRemoveRecent,
    required this.onClearAll,
    super.key,
  });

  final AsyncValue<List<String>> recent;
  final AsyncValue<List<Tag>> topTags;
  final AsyncValue<Map<ItemType, int>> typeCounts;
  final void Function(String query, {bool record}) onOpenQuery;
  final ValueChanged<ItemType?> onTypeSelected;
  final ValueChanged<String> onRemoveRecent;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final List<String> queries = recent.value ?? const <String>[];
    final List<Tag> tags = topTags.value ?? const <Tag>[];
    final Map<ItemType, int> counts =
        typeCounts.value ?? const <ItemType, int>{};
    final List<ItemType> suggestedTypes =
        ItemType.values
            .where((ItemType type) => (counts[type] ?? 0) > 0)
            .toList()
          ..sort((ItemType a, ItemType b) {
            final int byCount = (counts[b] ?? 0).compareTo(counts[a] ?? 0);
            return byCount != 0 ? byCount : a.index.compareTo(b.index);
          });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!recent.hasValue)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (queries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(
              children: <Widget>[
                Text(
                  SearchStrings.searchEmptyPromptTitle,
                  textAlign: TextAlign.center,
                  style: context.text.sectionTitle.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  SearchStrings.searchEmptyPromptBody,
                  textAlign: TextAlign.center,
                  style: context.text.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          )
        else ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  SearchStrings.searchRecentTitle,
                  style: context.text.labelLg.copyWith(color: c.textPrimary),
                ),
              ),
              TextButton(
                onPressed: onClearAll,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSpacing.compactMinButtonWidth,
                    AppSpacing.compactMinButtonHeight,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  foregroundColor: c.primary,
                ),
                child: Text(
                  SearchStrings.searchClearRecent,
                  style: context.text.bodySm.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final String query in queries)
                Semantics(
                  button: true,
                  label: query,
                  child: InkWell(
                    onTap: () => onOpenQuery(query),
                    borderRadius: AppRadii.pillRadius,
                    child: TagChip(
                      label: query,
                      prefix: '',
                      onRemove: () => onRemoveRecent(query),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (tags.isNotEmpty || suggestedTypes.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            SearchStrings.searchSuggestionsTitle,
            style: context.text.labelLg.copyWith(color: c.textPrimary),
          ),
          if (tags.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              SearchStrings.searchSuggestionsTags,
              style: context.text.uppercaseLabel.copyWith(
                color: c.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.x6),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final Tag tag in tags)
                  Semantics(
                    button: true,
                    label: tag.name,
                    child: InkWell(
                      onTap: () => onOpenQuery(tag.name, record: false),
                      borderRadius: AppRadii.pillRadius,
                      child: TagChip(label: tag.name),
                    ),
                  ),
              ],
            ),
          ],
          if (suggestedTypes.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              SearchStrings.searchSuggestionsTypes,
              style: context.text.uppercaseLabel.copyWith(
                color: c.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.x6),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final ItemType type in suggestedTypes)
                  Semantics(
                    button: true,
                    label: TypeBadge.shortLabelFor(type),
                    child: InkWell(
                      onTap: () => onTypeSelected(type),
                      borderRadius: AppRadii.pillRadius,
                      child: TagChip(
                        label: TypeBadge.shortLabelFor(type),
                        prefix: '',
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
