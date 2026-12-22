import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/backup_providers.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/open_external_url.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import 'settings_action_row.dart';
import 'settings_stat_row.dart';

/// INVENTED (C4): shared sheet shell for the factual S09 info sheets.
class SettingsInfoSheet extends StatelessWidget {
  const SettingsInfoSheet({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ...children,
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

Future<T?> _showSheet<T>(BuildContext context, Widget sheet) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => sheet,
  );
}

/// One factual statement with a leading icon.
class _FactRow extends StatelessWidget {
  const _FactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: c.textSecondary),
          const SizedBox(width: AppSpacing.x10),
          Expanded(
            child: Text(
              text,
              style: context.text.bodySm.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// INVENTED (C4): Privacy facts sheet. Every statement matches the shipped
/// code and manifest (see docs/BUILD_LOG.md, C4 privacy claims).
class PrivacySheet extends StatelessWidget {
  const PrivacySheet({super.key});

  /// Resolves with `true` when the empty privacy policy row was tapped.
  static Future<bool?> show(BuildContext context) =>
      _showSheet<bool>(context, const PrivacySheet());

  @override
  Widget build(BuildContext context) {
    final bool hasPolicy = AppConfig.privacyPolicyUrl.isNotEmpty;
    return SettingsInfoSheet(
      title: SettingsStrings.settingsPrivacy,
      subtitle: SettingsStrings.settingsPrivacySubtitle,
      children: <Widget>[
        const _FactRow(
          icon: AppIcons.database,
          text: SettingsStrings.settingsPrivacyFactLocal,
        ),
        const _FactRow(
          icon: AppIcons.verifiedUser,
          text: SettingsStrings.settingsPrivacyFactNoAccount,
        ),
        const _FactRow(
          icon: AppIcons.shield,
          text: SettingsStrings.settingsPrivacyFactNoNetwork,
        ),
        const _FactRow(
          icon: AppIcons.cloudUpload,
          text: SettingsStrings.settingsPrivacyFactBackup,
        ),
        const _FactRow(
          icon: AppIcons.openInNew,
          text: SettingsStrings.settingsPrivacyFactExternal,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsActionRow(
          icon: AppIcons.description,
          label: SettingsStrings.settingsPrivacyPolicyLabel,
          subtitle: hasPolicy
              ? AppConfig.privacyPolicyUrl
              : SettingsStrings.settingsNotAvailable,
          onTap: hasPolicy
              ? () => openExternalUrl(context, AppConfig.privacyPolicyUrl)
              : () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

/// INVENTED (C4): Permissions facts sheet, read from the release manifest.
class PermissionsSheet extends StatelessWidget {
  const PermissionsSheet({super.key});

  static Future<void> show(BuildContext context) =>
      _showSheet<void>(context, const PermissionsSheet());

  @override
  Widget build(BuildContext context) {
    const String status = SettingsStrings.settingsPermissionsNotRequested;
    return SettingsInfoSheet(
      title: SettingsStrings.settingsPermissions,
      subtitle: SettingsStrings.settingsPermissionsSubtitle,
      children: const <Widget>[
        _FactRow(
          icon: AppIcons.shield,
          text: SettingsStrings.settingsPermissionsNote,
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsPermissionsInternet,
          value: status,
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsPermissionsStorage,
          value: status,
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsPermissionsLocation,
          value: status,
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsPermissionsCamera,
          value: status,
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsPermissionsMicrophone,
          value: status,
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsPermissionsNotifications,
          value: status,
        ),
      ],
    );
  }
}

/// INVENTED (C4): Help & Support sheet. Links come from [AppConfig] and show
/// "Not available yet" while the config values are empty.
class HelpSheet extends StatelessWidget {
  const HelpSheet({super.key});

  /// Resolves with `true` when an empty link row was tapped.
  static Future<bool?> show(BuildContext context) =>
      _showSheet<bool>(context, const HelpSheet());

  @override
  Widget build(BuildContext context) {
    final bool hasHelp = AppConfig.helpUrl.isNotEmpty;
    final bool hasEmail = AppConfig.supportEmail.isNotEmpty;
    return SettingsInfoSheet(
      title: SettingsStrings.settingsHelp,
      subtitle: SettingsStrings.settingsHelpSubtitle,
      children: <Widget>[
        SettingsActionRow(
          icon: AppIcons.supportAgent,
          label: SettingsStrings.settingsHelpCenter,
          subtitle: hasHelp
              ? AppConfig.helpUrl
              : SettingsStrings.settingsNotAvailable,
          onTap: hasHelp
              ? () => openExternalUrl(context, AppConfig.helpUrl)
              : () => Navigator.of(context).pop(true),
        ),
        SettingsActionRow(
          icon: AppIcons.feedback,
          label: SettingsStrings.settingsEmailSupport,
          subtitle: hasEmail
              ? AppConfig.supportEmail
              : SettingsStrings.settingsNotAvailable,
          onTap: hasEmail
              ? () => openExternalUrl(context, AppConfig.supportEmailUri)
              : () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

/// INVENTED (C4): Send Feedback sheet. Uses the configured support email.
class FeedbackSheet extends StatelessWidget {
  const FeedbackSheet({super.key});

  /// Resolves with `true` when the empty email row was tapped.
  static Future<bool?> show(BuildContext context) =>
      _showSheet<bool>(context, const FeedbackSheet());

  @override
  Widget build(BuildContext context) {
    final bool hasEmail = AppConfig.supportEmail.isNotEmpty;
    return SettingsInfoSheet(
      title: SettingsStrings.settingsFeedback,
      subtitle: SettingsStrings.settingsFeedbackSubtitle,
      children: <Widget>[
        const _FactRow(
          icon: AppIcons.chatBubbleOutline,
          text: SettingsStrings.settingsFeedbackNote,
        ),
        SettingsActionRow(
          icon: AppIcons.feedback,
          label: SettingsStrings.settingsEmailSupport,
          subtitle: hasEmail
              ? AppConfig.supportEmail
              : SettingsStrings.settingsNotAvailable,
          onTap: hasEmail
              ? () => openExternalUrl(context, AppConfig.supportEmailUri)
              : () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

/// INVENTED (C4): About sheet. Resolves with `true` when the user taps
/// Open source licenses; the caller opens the license page after the sheet
/// closes.
class AboutSheet extends ConsumerWidget {
  const AboutSheet({super.key});

  static Future<bool?> show(BuildContext context) =>
      _showSheet<bool>(context, const AboutSheet());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppVersion? version = ref.watch(appVersionProvider).asData?.value;
    final String none = SettingsStrings.settingsNotAvailable;
    return SettingsInfoSheet(
      title: SettingsStrings.settingsAbout,
      subtitle: SettingsStrings.settingsAboutSubtitle,
      children: <Widget>[
        SettingsStatRow(
          label: SettingsStrings.settingsAboutAppName,
          value: SharedStrings.appTitle,
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsAboutVersion,
          value: version == null
              ? none
              : SettingsStrings.settingsVersion(version.version),
        ),
        SettingsStatRow(
          label: SettingsStrings.settingsAboutBuild,
          value: version == null ? none : version.buildNumber,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsActionRow(
          icon: AppIcons.description,
          label: SettingsStrings.settingsAboutLicenses,
          onTap: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
