import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S09 settings row (MOCKUP.md 4.13): 36px `surfaceAlt` icon tile, 14/600
/// title, one-line truncated subtitle, and either a trailing value + chevron
/// (with icon) or a custom trailing widget (e.g. the notifications switch).
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.value,
    this.valueEmphasis = false,
    this.compactValue = false,
    this.trailing,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Optional trailing value text before the chevron.
  final String? value;

  /// S09 "Theme" value uses `textSecondary`; other values use `textTertiary`.
  final bool valueEmphasis;

  /// Storage/Clear Cache values are 12px; about/version is 13px.
  final bool compactValue;

  /// Replaces the value + chevron (used for the notifications switch).
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final TextStyle valueStyle =
        (compactValue ? context.text.bodySm : context.text.labelMediumStrong)
            .copyWith(color: valueEmphasis ? c.textSecondary : c.textTertiary);

    return Semantics(
      button: trailing == null,
      label: title,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.x14,
            AppSpacing.sm,
            AppSpacing.x10,
            AppSpacing.sm,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: AppSpacing.smallIconTileSize,
                height: AppSpacing.smallIconTileSize,
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: AppRadii.cardRadius,
                ),
                child: Icon(icon, size: 21, color: c.textSecondary),
              ),
              const SizedBox(width: AppSpacing.x14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.resultTitle.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySm.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              if (trailing != null)
                trailing!
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (value != null)
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.settingsValueMaxWidth,
                        ),
                        child: Text(
                          value!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: valueStyle,
                        ),
                      ),
                    const SizedBox(width: AppSpacing.xxs),
                    Icon(
                      AppIcons.chevronRight,
                      size: 19,
                      color: c.textTertiary,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
