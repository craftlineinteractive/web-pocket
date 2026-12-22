/// Share-in contract between the app and the Android share sheet.
///
/// Pure Dart so widgets and tests never touch the platform channel directly.
library;

/// Content received from another app with `ACTION_SEND` and `text/plain`.
class SharedIncomingContent {
  const SharedIncomingContent({required this.text, this.subject});

  final String text;
  final String? subject;
}

abstract interface class ShareInGateway {
  /// Returns the share that launched the activity, or `null`.
  ///
  /// Each share intent is consumed once and never returned again.
  Future<SharedIncomingContent?> getInitialShare();

  /// Registers the callback for shares received while the activity runs.
  void setOnShareReceived(void Function(SharedIncomingContent content)? handler);

  /// Moves the task to the background so the user returns to the source app.
  Future<void> finishShare();
}
