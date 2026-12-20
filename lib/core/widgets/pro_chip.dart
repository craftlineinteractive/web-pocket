import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The "Go Pro" pill in every screen header (MOCKUP.md 4.3).
///
/// 32px high, fully rounded, primaryContainer background with a 20% primary
/// border, `workspace_premium` icon + label.
///
/// MOCKUP.md records that the dark S09 render wraps this label onto two lines,
/// so the label is pinned to a single line here.
class ProChip extends StatelessWidget {
  const ProChip({this.onTap, this.soft = false, super.key});

  final VoidCallback? onTap;

  /// S09 variant: `surfaceAlt` background, `border` outline and 13px label
  /// (MOCKUP.md S09 HTML). Still single-line.
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color background = soft ? c.surfaceAlt : c.primaryContainer;
    final Color border = soft ? c.border : c.primary.withValues(alpha: 0.2);
    final TextStyle labelStyle =
        (soft ? context.text.proChipLarge : context.text.proChip).copyWith(
          color: c.primary,
        );

    return Semantics(
      button: true,
      label: SharedStrings.goPro,
      child: Material(
        color: background,
        shape: StadiumBorder(side: BorderSide(color: border)),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Container(
            height: AppSpacing.proChipHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  AppIcons.workspacePremium,
                  size: soft ? 17 : 16,
                  color: c.primary,
                ),
                const SizedBox(width: AppSpacing.x6),
                Text(
                  SharedStrings.goPro,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: labelStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
