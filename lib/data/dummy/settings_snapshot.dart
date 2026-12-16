/// Static display values for S09 Settings (MOCKUP.md section 6, S09).
///
/// Presentation-only dummy copy until a real settings repository exists.
/// Nothing in the mockup's Settings screen is derivable from the saved items,
/// so every value here is static. The storage sizes, version and build number
/// are the exact strings in the mockup HTML.
class SettingsSnapshot {
  const SettingsSnapshot({
    required this.themeValue,
    required this.storageUsedLabel,
    required this.cacheLabel,
    required this.versionLabel,
    required this.footerLabel,
    required this.notificationsEnabled,
  });

  /// The single dummy instance read by S09.
  static const SettingsSnapshot dummy = SettingsSnapshot(
    themeValue: 'System Default',
    storageUsedLabel: '38.4 MB',
    cacheLabel: '14.2 MB',
    versionLabel: 'Version 1.0.0',
    footerLabel: 'Digital Content Vault • Build 142',
    notificationsEnabled: true,
  );

  final String themeValue;
  final String storageUsedLabel;
  final String cacheLabel;
  final String versionLabel;
  final String footerLabel;
  final bool notificationsEnabled;
}
