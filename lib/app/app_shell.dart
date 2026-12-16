import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/widgets/app_bottom_nav.dart';
import '../features/collections/presentation/collections_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/library/presentation/saved_screen.dart';
import '../features/placeholders/tab_placeholder_screen.dart';

/// App shell: four tabs kept alive in an [IndexedStack] with the fixed bottom
/// navigation bar. Tab state (selected chip, scroll offset) survives switching.
///
/// Owns a single [ValueNotifier<int>] ([_tabIndex]) for the active tab and
/// passes it down to tab screens so cross-tab actions (such as "See All") can
/// switch tabs without a routing or state-management package.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ValueNotifier<int> _tabIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _tabIndex.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    if (index == _tabIndex.value) return;
    _tabIndex.value = index;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _tabIndex,
      builder: (BuildContext context, int selectedIndex, _) {
        return Scaffold(
          body: IndexedStack(
            index: selectedIndex,
            children: <Widget>[
              HomeScreen(tabIndex: _tabIndex),
              SavedScreen(tabIndex: _tabIndex),
              CollectionsScreen(tabIndex: _tabIndex),
              const TabPlaceholderScreen(title: AppStrings.navSettings),
            ],
          ),
          bottomNavigationBar: AppBottomNav(
            selectedIndex: selectedIndex,
            onSelected: _onDestinationSelected,
          ),
        );
      },
    );
  }
}
