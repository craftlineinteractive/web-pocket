import 'package:flutter/services.dart';

import '../share/share_in_gateway.dart';

/// [ShareInGateway] backed by the native Android channel
/// `web_pocket/share_in` (see `MainActivity.kt`).
class MethodChannelShareInGateway implements ShareInGateway {
  MethodChannelShareInGateway({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName) {
    _channel.setMethodCallHandler(_handleCall);
  }

  static const String channelName = 'web_pocket/share_in';

  final MethodChannel _channel;
  void Function(SharedIncomingContent content)? _onShareReceived;

  Future<Object?> _handleCall(MethodCall call) async {
    if (call.method == 'shareReceived') {
      final SharedIncomingContent? content = _fromMap(call.arguments);
      if (content != null) _onShareReceived?.call(content);
    }
    return null;
  }

  static SharedIncomingContent? _fromMap(Object? raw) {
    if (raw is! Map) return null;
    final Object? text = raw['text'];
    if (text is! String || text.trim().isEmpty) return null;
    final Object? subject = raw['subject'];
    return SharedIncomingContent(
      text: text,
      subject: subject is String && subject.trim().isNotEmpty ? subject : null,
    );
  }

  @override
  Future<SharedIncomingContent?> getInitialShare() async {
    final Map<Object?, Object?>? raw = await _channel
        .invokeMapMethod<Object?, Object?>('getInitialShare');
    return _fromMap(raw);
  }

  @override
  void setOnShareReceived(void Function(SharedIncomingContent content)? handler) {
    _onShareReceived = handler;
  }

  @override
  Future<void> finishShare() async {
    await _channel.invokeMethod<void>('finishShare');
  }
}
