import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';

class LabeledTextField extends StatelessWidget {
  const new({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autocorrect = false,
    super.key,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool autocorrect;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(label, style: AppTextStyles.infoLabel),
        SizedBox(
          height: 72,
          child: TextField(
            controller: controller,
            expands: true,
            maxLines: null,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            autocorrect: autocorrect,
            enableSuggestions: autocorrect,
            style: AppTextStyles.fieldValue,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.fieldHint,
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.all(12),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
