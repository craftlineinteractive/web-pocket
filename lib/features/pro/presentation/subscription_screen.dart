import 'package:material_ui/material_ui.dart';

/// S10 - Subscription / "Go Pro" paywall.
///
/// Route target added with the navigation plumbing; the screen UI is built in
/// the follow-up subscription-screen commit.
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox.shrink());
  }
}
