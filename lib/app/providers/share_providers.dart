import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/share_in_channel_gateway.dart';
import '../../data/share/share_in_gateway.dart';

/// Share-in bridge to Android. Tests override this with a fake gateway.
final Provider<ShareInGateway> shareInGatewayProvider = Provider<ShareInGateway>(
  (Ref ref) => MethodChannelShareInGateway(),
);
