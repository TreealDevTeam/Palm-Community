import 'package:flutter/painting.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';

abstract final class AppTextStyles {
  static const headline = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 48,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.white,
  );

  static const heading = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 36,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.white,
  );

  static const subtitle = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 24,
    height: 1.2,
    color: AppColors.white,
  );

  static const button = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.primary,
  );

  static const buttonOnDark = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.white,
  );

  static const cardTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 30,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.textDark,
  );

  static const infoLabel = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.textDark,
  );

  static const infoValue = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 28,
    height: 1.2,
    color: AppColors.textDark,
  );

  static const countdown = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.danger,
  );

  static const fieldHint = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 24,
    color: AppColors.textLight,
  );

  static const fieldValue = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 24,
    color: AppColors.textDark,
  );

  static const body = TextStyle(
    fontFamily: AppFonts.grotesk,
    fontSize: 24,
    height: 1.2,
    color: AppColors.textDark,
  );
}
