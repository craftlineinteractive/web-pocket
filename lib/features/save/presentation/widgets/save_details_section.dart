import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_field.dart';

/// S06 "Additional Details" section: Title input and Description textarea.
class SaveDetailsSection extends StatelessWidget {
  const SaveDetailsSection({
    required this.titleController,
    required this.descriptionController,
    super.key,
  });

  final TextEditingController titleController;
  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          SaveStrings.saveAdditionalDetails,
          style: context.text.fieldLabel.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          SaveStrings.saveTitleLabel.toUpperCase(),
          style: context.text.uppercaseLabel.copyWith(color: c.textTertiary),
        ),
        const SizedBox(height: AppSpacing.x6),
        AppTextField(
          controller: titleController,
          hint: SaveStrings.saveTitleHint,
          height: AppSpacing.inputHeight,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          SaveStrings.saveDescriptionLabel.toUpperCase(),
          style: context.text.uppercaseLabel.copyWith(color: c.textTertiary),
        ),
        const SizedBox(height: AppSpacing.x6),
        AppTextField(
          controller: descriptionController,
          hint: SaveStrings.saveDescriptionHint,
          multiline: true,
        ),
      ],
    );
  }
}
