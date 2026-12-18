import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Token-driven form text field (S06 pattern, shared form primitive).
///
/// Filled 16px-radius container; the focus state is a 1.5dp primary outline.
/// Single-line fields are 48px (or [height]) tall; [multiline] fields grow to
/// their line count. The field is a real input, but nothing is persisted in
/// the UI-only phase.
class AppTextField extends StatefulWidget {
  const AppTextField({
    this.controller,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.multiline = false,
    this.height,
    this.keyboardType,
    this.textInputAction,
    this.backgroundColor,
    this.fillColor,
    super.key,
  });

  final TextEditingController? controller;
  final String? hint;
  final IconData? prefixIcon;

  /// Optional trailing widget inside single-line fields (e.g. the Paste button).
  final Widget? suffix;
  final bool multiline;
  final double? height;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// Outer field background; defaults to `surface`.
  final Color? backgroundColor;

  /// Inner input background; defaults to transparent (same as the outer field).
  final Color? fillColor;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus != _focused) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  InputDecoration _decoration(BuildContext context) {
    final AppColors c = context.colors;
    final TextStyle hintStyle = (widget.multiline
            ? context.text.bodyCompact
            : context.text.bodyMd)
        .copyWith(color: c.textTertiary);
    return InputDecoration(
      hintText: widget.hint,
      hintStyle: hintStyle,
      filled: false,
      isDense: true,
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color background =
        widget.fillColor ?? widget.backgroundColor ?? c.surfaceAlt;
    final TextStyle textStyle = (widget.multiline
            ? context.text.bodyCompact
            : context.text.bodyMd)
        .copyWith(color: c.textPrimary);

    final Widget field = TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      style: textStyle,
      cursorColor: c.primary,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.multiline ? 2 : 1,
      minLines: widget.multiline ? 2 : 1,
      decoration: _decoration(context),
    );

    if (widget.multiline) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadii.inputRadius,
          border: _focused
              ? appFocusBorder(c.primary)
              : Border.all(color: AppColors.transparent),
        ),
        child: field,
      );
    }

    return Container(
      height: widget.height ?? AppSpacing.inputHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.inputRadius,
        border: _focused
            ? appFocusBorder(c.primary)
            : Border.all(color: AppColors.transparent),
      ),
      child: Row(
        children: <Widget>[
          if (widget.prefixIcon != null) ...<Widget>[
            Icon(widget.prefixIcon, size: 19, color: c.textTertiary),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(child: field),
          if (widget.suffix != null) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            widget.suffix!,
          ],
        ],
      ),
    );
  }
}
