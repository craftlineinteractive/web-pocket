import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'pro_chip.dart';

/// Back-navigation header (MOCKUP.md 4.2, variant 2) for pushed screens
/// such as S04 Collection Details and S05 Content Details.
///
/// Includes a 48x48 accessible back button, expandable title + optional
/// subtitle, trailing [ProChip], and a 1px bottom divider.
class AppBackHeader extends StatelessWidget {
  const AppBackHeader({
    required this.title,
    this.subtitle,
    this.onBack,
    this.onProTap,
    this.backgroundColor,
    this.largeTitle = true,
    this.showBack = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final VoidCallback? onProTap;
  final Color? backgroundColor;

  /// S04 uses 20px bold (`backHeaderTitle`); S05 uses 17-18px semibold.
  final bool largeTitle;

  /// S06 draws no back arrow in the mockup; its header is title + Go Pro only.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? c.surface,
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            showBack ? AppSpacing.sm : AppSpacing.screenPadding,
            AppSpacing.xs,
            AppSpacing.screenPadding,
            AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              if (showBack) ...<Widget>[
                IconButton(
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  tooltip: CollectionDetailsStrings.backTooltip,
                  iconSize: 22,
                  icon: Icon(AppIcons.arrowBack, color: c.textPrimary),
                ),
                const SizedBox(width: AppSpacing.xxs),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (largeTitle
                                  ? context.text.backHeaderTitle
                                  : context.text.headlineSm)
                              .copyWith(color: c.textPrimary),
                    ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.hairline),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.meta.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ProChip(onTap: onProTap),
            ],
          ),
        ),
      ),
    );
  }
}
