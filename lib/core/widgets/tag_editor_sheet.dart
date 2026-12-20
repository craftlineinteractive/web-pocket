import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/domain/tag_normalizer.dart';
import '../../features/library/providers/library_providers.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/error_message.dart';
import 'app_bottom_sheet.dart';
import 'app_text_field.dart';
import 'tag_chip.dart';

/// INVENTED (C2): minimal tag editor sheet. Current tags are removable chips;
/// a text field + Add button appends a tag; suggestions are existing tags not
/// yet applied. Done returns the edited list (or null on dismiss).
class TagEditorSheet extends ConsumerStatefulWidget {
  const TagEditorSheet({required this.initialTags, super.key});

  final List<String> initialTags;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> initialTags,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TagEditorSheet(initialTags: initialTags),
    );
  }

  @override
  ConsumerState<TagEditorSheet> createState() => _TagEditorSheetState();
}

class _TagEditorSheetState extends ConsumerState<TagEditorSheet> {
  late final List<String> _tags = List<String>.of(widget.initialTags);
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(String raw) {
    try {
      final String name = normalizeTagName(raw);
      final bool exists = _tags.any(
        (String t) => t.toLowerCase() == name.toLowerCase(),
      );
      setState(() {
        _error = null;
        if (!exists) _tags.add(name);
      });
      _controller.clear();
    } catch (error) {
      setState(() => _error = messageForError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final List<String> allTags =
        ref
            .watch(allTagsProvider)
            .asData
            ?.value
            .map((tag) => tag.name)
            .toList(growable: false) ??
        const <String>[];
    final List<String> suggestions = allTags
        .where(
          (String name) =>
              !_tags.any((String t) => t.toLowerCase() == name.toLowerCase()),
        )
        .toList(growable: false);
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.65;

    return AppBottomSheet(
      title: CollectionsStrings.collectionsTagEditorTitle,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Wrap(
                spacing: AppSpacing.x6,
                runSpacing: AppSpacing.x6,
                children: <Widget>[
                  for (final String tag in _tags)
                    TagChip(
                      label: tag,
                      onRemove: () => setState(() => _tags.remove(tag)),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      controller: _controller,
                      hint: CollectionsStrings.collectionsTagEditorHint,
                      height: AppSpacing.inputHeight,
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  TextButton(
                    onPressed: () => _add(_controller.text),
                    style: TextButton.styleFrom(
                      foregroundColor: c.primary,
                      minimumSize: const Size(
                        AppSpacing.minTapTarget,
                        AppSpacing.inputHeight,
                      ),
                    ),
                    child: Text(
                      CollectionsStrings.collectionsTagEditorAdd,
                      style: context.text.button.copyWith(color: c.primary),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _error!,
                  style: context.text.bodySm.copyWith(color: c.error),
                ),
              ],
              if (suggestions.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  CollectionsStrings.collectionsTagEditorSuggestions,
                  style: context.text.meta.copyWith(color: c.textTertiary),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.x6,
                  runSpacing: AppSpacing.x6,
                  children: <Widget>[
                    for (final String name in suggestions)
                      _SuggestionChip(name: name, onTap: () => _add(name)),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(List<String>.unmodifiable(_tags)),
                style: FilledButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: c.onPrimary,
                  minimumSize: const Size.fromHeight(
                    AppSpacing.compactButtonHeight,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: context.text.button,
                ),
                child: Text(
                  CollectionsStrings.collectionsTagEditorDone,
                  style: context.text.button.copyWith(color: c.onPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Semantics(
      button: true,
      label: name,
      child: Material(
        color: c.primaryContainer,
        borderRadius: AppRadii.pillRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.pillRadius,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadii.pillRadius,
              border: appBorder(c.border),
            ),
            child: Text(
              '+ $name',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.badge.copyWith(color: c.primary),
            ),
          ),
        ),
      ),
    );
  }
}
