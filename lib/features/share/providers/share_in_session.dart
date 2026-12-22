import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/share/shared_text_parser.dart';

/// One share-in session: the content shown on S06 and how closing behaves.
class ShareInSession {
  const ShareInSession({
    required this.id,
    required this.content,
    required this.finishOnClose,
  });

  final int id;
  final ParsedSharedText content;

  /// True when the app was not in the foreground when the share arrived (cold
  /// start or brought back from the background). Save and cancel then move the
  /// task back to the source app. False when the user was already in the app:
  /// S06 closes back to the screen under it and the app stays open.
  final bool finishOnClose;
}

/// State of the share-in form that is currently open.
class ShareInSessionState {
  const ShareInSessionState({
    required this.id,
    required this.content,
    required this.finishOnClose,
    required this.edited,
    required this.revision,
  });

  final int id;
  final ParsedSharedText content;
  final bool finishOnClose;
  final bool edited;

  /// Increments when an untouched form is replaced by a new share intent.
  final int revision;

  ShareInSessionState copyWith({
    ParsedSharedText? content,
    bool? edited,
    int? revision,
  }) {
    return ShareInSessionState(
      id: id,
      content: content ?? this.content,
      finishOnClose: finishOnClose,
      edited: edited ?? this.edited,
      revision: revision ?? this.revision,
    );
  }
}

class ShareInSessionController extends Notifier<ShareInSessionState?> {
  @override
  ShareInSessionState? build() => null;

  void open(ShareInSession session) {
    state = ShareInSessionState(
      id: session.id,
      content: session.content,
      finishOnClose: session.finishOnClose,
      edited: false,
      revision: 0,
    );
  }

  /// Replaces the content of the untouched open form (same route, same id).
  void replaceContent(int id, ParsedSharedText content) {
    final ShareInSessionState? current = state;
    if (current == null || current.id != id) return;
    state = current.copyWith(
      content: content,
      edited: false,
      revision: current.revision + 1,
    );
  }

  void markEdited(int id, bool edited) {
    final ShareInSessionState? current = state;
    if (current == null || current.id != id || current.edited == edited) {
      return;
    }
    state = current.copyWith(edited: edited);
  }

  void close(int id) {
    if (state?.id == id) state = null;
  }
}

final NotifierProvider<ShareInSessionController, ShareInSessionState?>
shareInSessionProvider =
    NotifierProvider<ShareInSessionController, ShareInSessionState?>(
      ShareInSessionController.new,
    );
