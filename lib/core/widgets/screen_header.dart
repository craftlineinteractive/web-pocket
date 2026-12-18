import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'pro_chip.dart';

/// Title header for the tab screens (MOCKUP.md 4.2, variant 1).
///
/// 26px/600 title with a 12px subtitle on the left and the Go Pro chip on the
/// right. The back-arrow variant belongs to S04/S05 and is not built here.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    required this.title,
    required this.subtitle,
    this.onProTap,
    this.boldTitle = false,
    this.largeSubtitle = false,
    this.softProChip = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onProTap;

  /// S09 uses a 26px/700 title and a 13px subtitle (`text-[26px] font-bold`).
  final bool boldTitle;
  final bool largeSubtitle;

  /// S09 uses the soft `surfaceAlt` ProChip variant.
  final bool softProChip;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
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
                    (boldTitle
                            ? context.text.screenTitleBold
                            : context.text.screenTitle)
                        .copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (largeSubtitle
                            ? context.text.screenSubtitleLarge
                            : context.text.screenSubtitle)
                        .copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        ProChip(onTap: onProTap, soft: softProChip),
      ],
    );
  }
}
