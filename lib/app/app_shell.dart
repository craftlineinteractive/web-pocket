import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/widgets/app_bottom_nav.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/library/presentation/saved_screen.dart';
import '../features/placeholders/tab_placeholder_screen.dart';

/// App shell: four tabs kept alive in an [IndexedStack] with the fixed bottom
/// navigation bar. Tab state (selected chip, scroll offset) survives switching.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _onDestinationSelected(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const <Widget>[
          HomeScreen(),
          SavedScreen(),
          TabPlaceholderScreen(title: AppStrings.navCollections),
          TabPlaceholderScreen(title: AppStrings.navSettings),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: _selectedIndex,
        onSelected: _onDestinationSelected,
      ),
    );
  }
}
