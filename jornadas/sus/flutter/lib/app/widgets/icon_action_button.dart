import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/theme/app_text_styles.dart';

class IconActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    this.onPressed,
    super.key,
  });

  final String icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 160,
    child: Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              SvgPicture.asset(icon, width: 40, height: 40),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.button,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
