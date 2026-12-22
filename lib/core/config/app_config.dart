/// Build-time configuration for contact and policy links.
///
/// The contact, privacy policy and help values are NOT set yet and stay
/// empty. The UI shows "Not available yet" for an empty value and never
/// invents an address or URL. A product decision is needed to fill them.
abstract final class AppConfig {
  /// Support / feedback email address (empty: NEEDS DECISION).
  static const String supportEmail = '';

  /// Privacy policy URL (empty: NEEDS DECISION).
  static const String privacyPolicyUrl = '';

  /// Help center URL (empty: NEEDS DECISION).
  static const String helpUrl = '';

  /// Play Store listing URL built from the Android application id
  /// (`com.craftlineinteractive.webpocket`). The listing may not exist until
  /// the app is published.
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details'
      '?id=com.craftlineinteractive.webpocket';

  /// `mailto:` link for [supportEmail], or empty when no address is set.
  static String get supportEmailUri =>
      supportEmail.isEmpty ? '' : 'mailto:$supportEmail';
}
