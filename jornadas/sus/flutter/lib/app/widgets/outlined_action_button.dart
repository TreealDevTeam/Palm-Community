import 'package:material_ui/material_ui.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';

class OutlinedActionButton extends StatelessWidget {
  const new({required this.label, this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 72,
    width: double.infinity,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      child: Text(label, style: AppTextStyles.buttonOnDark),
    ),
  );
}
