import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/saved_content_tile.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../data/dummy/library_loader.dart';
import '../../../data/dummy/library_snapshot.dart';
import '../../../data/models/saved_item.dart';
import 'widgets/saved_list_toolbar.dart';

/// S02 - Saved ("Everything you've collected.").
///
/// Populated state only; the mockups define no empty or loading state for this
/// screen (MOCKUP.md section 6, S02).
class SavedScreen extends StatefulWidget {
  const SavedScreen({this.tabIndex, super.key});

  /// Shell tab notifier passed through to pushed detail screens.
  final ValueNotifier<int>? tabIndex;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late final Future<LibrarySnapshot> _future = LibraryLoader.load();
  int _selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: FutureBuilder<LibrarySnapshot>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<LibrarySnapshot> snap) {
          final LibrarySnapshot? data = snap.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _SavedBody(
            data: data,
            selectedFilter: _selectedFilter,
            tabIndex: widget.tabIndex,
            onFilterSelected: (int index) {
              setState(() => _selectedFilter = index);
            },
          );
        },
      ),
    );
  }
}

class _SavedBody extends StatelessWidget {
  const _SavedBody({
    required this.data,
    required this.selectedFilter,
    required this.onFilterSelected,
    this.tabIndex,
  });

  final LibrarySnapshot data;
  final int selectedFilter;
  final ValueChanged<int> onFilterSelected;
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
            AppSpacing.screenPadding,
            0,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              ScreenHeader(
                title: AppStrings.savedTitle,
                subtitle: AppStrings.savedSubtitle,
                onProTap: () => AppNavigator.openSubscription(context),
              ),
              const SizedBox(height: 14),
              AppSearchField(
                hint: AppStrings.savedSearchHint,
                onTap: () => AppNavigator.openSearch(
                  context,
                  tabIndex: tabIndex,
                ),
                // TODO(logic): open the search filters sheet.
                onFilterTap: () {},
              ),
              const SizedBox(height: 14),
              FilterChipBar(
                selectedIndex: selectedFilter,
                onSelected: onFilterSelected,
              ),
              const SizedBox(height: 12),
              SavedListToolbar(
                itemCount: data.itemsOfType(null).length,
                // TODO(logic): open the sort menu (Recently Saved / Oldest...).
                onSortTap: () {},
                // TODO(logic): switch to the grid layout (not designed yet).
                onViewModeTap: () {},
              ),
            ]),
          ),
        ),
        if (data.items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  AppStrings.savedSubtitle,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMd.copyWith(color: c.textSecondary),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.bottomNavClearance,
            ),
            sliver: SliverList.separated(
              itemCount: data.items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.listGap),
              itemBuilder: (BuildContext context, int index) {
                final SavedItem item = data.items[index];
                return SavedContentTile(
                  item: item,
                  onTap: () => AppNavigator.openItem(
                    context,
                    item.id,
                    tabIndex: tabIndex,
                  ),
                  onMorePressed: (BuildContext anchor) =>
                      ItemActionMenu.show(
                    anchor,
                    showRemoveFromCollection: item.collectionId != null,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
