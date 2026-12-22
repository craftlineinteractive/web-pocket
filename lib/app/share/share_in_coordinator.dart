import 'package:material_ui/material_ui.dart';

import '../../data/share/share_in_gateway.dart';
import '../../data/share/shared_text_parser.dart';
import '../../features/share/providers/share_in_session.dart';

/// Coordinates share-in events, S06 sessions and navigation.
///
/// Rules:
/// - Cold-start / background shares push S06 over the shell. Closing S06 pops
///   it and calls [ShareInGateway.finishShare] (task moves to the back).
/// - Shares that arrive while the app is in the foreground push S06 over the
///   current screen and close back to that screen WITHOUT finishShare.
/// - Two intents in a row while an untouched share-in S06 is open replace its
///   content on the same route; an edited S06 gets a new route on top.
/// - An identical intent (same text and subject) within one second is ignored.
/// - Events that arrive before the navigator exists are queued and flushed
///   after the first frame.
class ShareInCoordinator {
  ShareInCoordinator({
    required this.gateway,
    required this.clock,
    required this.onOpenSession,
    required this.onReplaceSession,
    required this.onPushSession,
    required this.isEdited,
    required this.activeSessionId,
  });

  final ShareInGateway gateway;
  final DateTime Function() clock;
  final void Function(ShareInSession session) onOpenSession;
  final void Function(int id, ParsedSharedText content) onReplaceSession;
  final void Function(NavigatorState navigator, ShareInSession session)
  onPushSession;
  final bool Function() isEdited;
  final int? Function() activeSessionId;

  final SharedTextParser _parser = const SharedTextParser();
  final List<_PendingShare> _queue = <_PendingShare>[];

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _started = false;
  bool _waitingFrame = false;
  int _nextId = 1;
  String? _lastText;
  String? _lastSubject;
  DateTime? _lastAt;

  /// Subscribes to the gateway and drains the launch intent.
  Future<void> start({
    required GlobalKey<NavigatorState> navigatorKey,
    required bool Function() isForeground,
  }) async {
    _navigatorKey = navigatorKey;
    if (!_started) {
      _started = true;
      gateway.setOnShareReceived((SharedIncomingContent content) {
        handleIncoming(content, foreground: isForeground());
      });
    }
    // Wait for the first frame so the navigator exists.
    await Future<void>.microtask(() {});
    try {
      final SharedIncomingContent? initial = await gateway.getInitialShare();
      if (initial != null) handleIncoming(initial, foreground: false);
    } catch (_) {
      // A broken platform channel must never stop the app from starting.
    }
    _scheduleFlush();
  }

  /// Accepts one share intent. Queues it when the navigator is not ready.
  void handleIncoming(
    SharedIncomingContent content, {
    required bool foreground,
  }) {
    final ParsedSharedText? parsed = _parser.parse(
      text: content.text,
      subject: content.subject,
    );
    if (parsed == null) return;
    final DateTime now = clock();
    if (_lastAt != null &&
        _lastText == content.text &&
        _lastSubject == content.subject &&
        now.difference(_lastAt!).inMilliseconds.abs() < 1000) {
      return;
    }
    _lastText = content.text;
    _lastSubject = content.subject;
    _lastAt = now;
    _queue.add(
      _PendingShare(parsed: parsed, foreground: foreground),
    );
    _scheduleFlush();
  }

  /// Flushes queued events once the navigator is available.
  void flush() {
    if (_queue.isEmpty) return;
    final NavigatorState? navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      _retryAfterFrame();
      return;
    }
    while (_queue.isNotEmpty) {
      final _PendingShare event = _queue.removeAt(0);
      _dispatch(navigator, event);
    }
  }

  void dispose() {
    gateway.setOnShareReceived(null);
    _queue.clear();
  }

  void _scheduleFlush() {
    flush();
  }

  void _retryAfterFrame() {
    if (_waitingFrame) return;
    _waitingFrame = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waitingFrame = false;
      flush();
    });
  }

  void _dispatch(NavigatorState navigator, _PendingShare event) {
    final int? activeId = activeSessionId();
    if (activeId != null && !isEdited()) {
      onReplaceSession(activeId, event.parsed);
      return;
    }
    final ShareInSession session = ShareInSession(
      id: _nextId++,
      content: event.parsed,
      finishOnClose: !event.foreground,
    );
    onOpenSession(session);
    onPushSession(navigator, session);
  }
}

class _PendingShare {
  const _PendingShare({required this.parsed, required this.foreground});

  final ParsedSharedText parsed;
  final bool foreground;
}
