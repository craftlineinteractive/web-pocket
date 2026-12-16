import 'package:material_ui/material_ui.dart';

/// S07 - Search.
///
/// Route target added with the navigation plumbing; the screen UI is built in
/// the follow-up search-screen commit.
class SearchScreen extends StatelessWidget {
  const SearchScreen({
    this.scopeCollectionId,
    this.tabIndex,
    super.key,
  });

  /// Collection scope requested by S04 (visual only; the mockup designs no
  /// scope indicator, so it is not rendered).
  final String? scopeCollectionId;

  /// Shell tab notifier passed through to S05.
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox.shrink());
  }
}
