import 'package:share_plus/share_plus.dart';

import '../share/share_out_gateway.dart';

/// [ShareOutGateway] backed by `share_plus`.
class SharePlusShareOutGateway implements ShareOutGateway {
  const SharePlusShareOutGateway();

  @override
  Future<void> shareText({required String text, String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject),
    );
  }
}
