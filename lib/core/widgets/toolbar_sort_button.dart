import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Sort control shared by the S03 and S04 toolbars.
///
/// Wide layouts show the current sort value with a chevron (capped at
/// `AppSpacing.sortControlMaxWidth`). Narrow layouts ([compact]) show an
/// icon-only button with a tooltip and semantics label, so the toolbar title
/// keeps its full text at 360dp.
class ToolbarSortButton extends StatelessWidget {
  const ToolbarSortButton({
    required this.label,
    required this.compact,
    this.onTap,
    super.key,
  });

  final String label;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    if (compact) {
      return Semantics(
        button: true,
        label: '${SavedStrings.sortTooltip}: $label',
        child: IconButton(
          onPressed: onTap,
          tooltip: SavedStrings.sortTooltip,
          iconSize: 22,
          icon: Icon(AppIcons.sort, color: c.textSecondary),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppSpacing.sortControlMaxWidth,
      ),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, AppSpacing.minTapTarget),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.textButton.copyWith(color: c.textSecondary),
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            Icon(AppIcons.expandMore, size: 16, color: c.textSecondary),
          ],
        ),
      ),
    );
  }
}
