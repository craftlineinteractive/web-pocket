import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/domain/url_normalizer.dart';
import '../constants/app_strings.dart';
import '../widgets/app_feedback.dart';

/// Opens a saved item's original URL in the external browser.
///
/// Only validated http/https URLs are passed to url_launcher. A missing URL,
/// an invalid URL or a launch failure shows a SnackBar and never throws.
Future<bool> openOriginalUrl(BuildContext context, String? rawUrl) async {
  if (rawUrl == null || rawUrl.trim().isEmpty) {
    AppFeedback.show(context, ItemActionStrings.itemNoUrlMessage);
    return false;
  }
  if (normalizeUrl(rawUrl) == null) {
    AppFeedback.show(context, ItemActionStrings.itemOpenFailedMessage);
    return false;
  }
  try {
    final bool launched = await launchUrl(
      Uri.parse(rawUrl.trim()),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      AppFeedback.show(context, ItemActionStrings.itemOpenFailedMessage);
    }
    return launched;
  } catch (_) {
    if (context.mounted) {
      AppFeedback.show(context, ItemActionStrings.itemOpenFailedMessage);
    }
    return false;
  }
}
