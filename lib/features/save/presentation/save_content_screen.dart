import 'package:material_ui/material_ui.dart';

/// S06 - Save New Content.
///
/// Route target added with the navigation plumbing; the screen UI is built in
/// the follow-up save-screen commit.
class SaveContentScreen extends StatelessWidget {
  const SaveContentScreen({
    this.preselectedCollectionId,
    this.tabIndex,
    super.key,
  });

  /// Collection preselected by S04 "Add Content" (visual only).
  final String? preselectedCollectionId;

  /// Shell tab notifier, used by the bottom navigation.
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox.shrink());
  }
}
