/// Share-out contract for the system share sheet (pure Dart).
library;

abstract interface class ShareOutGateway {
  /// Opens the system share sheet with [text] and an optional [subject].
  Future<void> shareText({required String text, String? subject});
}
