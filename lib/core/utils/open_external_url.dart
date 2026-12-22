import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_strings.dart';
import '../widgets/app_feedback.dart';

/// Opens an external http, https or mailto link in another application.
///
/// An empty link shows [SettingsStrings.settingsNotAvailable]; an invalid
/// scheme or a launch failure shows [SettingsStrings.settingsLinkFailed].
/// This function never throws.
Future<bool> openExternalUrl(BuildContext context, String rawUrl) async {
  final String trimmed = rawUrl.trim();
  if (trimmed.isEmpty) {
    AppFeedback.show(context, SettingsStrings.settingsNotAvailable);
    return false;
  }
  final Uri? uri = Uri.tryParse(trimmed);
  final String scheme = uri?.scheme ?? '';
  if (uri == null ||
      (scheme != 'http' && scheme != 'https' && scheme != 'mailto')) {
    AppFeedback.show(context, SettingsStrings.settingsLinkFailed);
    return false;
  }
  try {
    final bool launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      AppFeedback.show(context, SettingsStrings.settingsLinkFailed);
    }
    return launched;
  } catch (_) {
    if (context.mounted) {
      AppFeedback.show(context, SettingsStrings.settingsLinkFailed);
    }
    return false;
  }
}
