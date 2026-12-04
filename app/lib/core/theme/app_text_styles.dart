import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Baloo 2 for headings and buttons, Nunito for everything else.
class AppTextStyles {
  static const displayLarge = TextStyle(
    fontFamily: AppTypography.headingFont,
    fontSize: 56,
    height: 1,
    fontWeight: AppTypography.fwExtraBold,
    color: AppColors.textPrimary,
  );

  static const displayMedium = TextStyle(
    fontFamily: AppTypography.headingFont,
    fontSize: 32,
    height: 1.15,
    fontWeight: AppTypography.fwExtraBold,
    color: AppColors.textPrimary,
  );

  static const headingLarge = TextStyle(
    fontFamily: AppTypography.headingFont,
    fontSize: 26,
    height: 1.15,
    fontWeight: AppTypography.fwExtraBold,
    color: AppColors.textPrimary,
  );

  static const headingMedium = TextStyle(
    fontFamily: AppTypography.headingFont,
    fontSize: 21,
    height: 1.15,
    fontWeight: AppTypography.fwBold,
    color: AppColors.textPrimary,
  );

  static const titleLarge = TextStyle(
    fontFamily: AppTypography.headingFont,
    fontSize: 19,
    height: 1.15,
    fontWeight: AppTypography.fwBold,
    color: AppColors.textPrimary,
  );

  static const bodyLarge = TextStyle(
    fontFamily: AppTypography.bodyFont,
    fontSize: 16,
    fontWeight: AppTypography.fwBold,
    color: AppColors.textPrimary,
  );

  static const bodyMedium = TextStyle(
    fontFamily: AppTypography.bodyFont,
    fontSize: 15,
    fontWeight: AppTypography.fwBold,
    color: AppColors.textSecondary,
  );

  static const caption = TextStyle(
    fontFamily: AppTypography.bodyFont,
    fontSize: 14,
    fontWeight: AppTypography.fwExtraBold,
    color: AppColors.textSecondary,
  );

  static const button = TextStyle(
    fontFamily: AppTypography.headingFont,
    fontSize: 19,
    height: 1.15,
    fontWeight: AppTypography.fwBold,
    color: AppColors.textOnPrimary,
  );
}
