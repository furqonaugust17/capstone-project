import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';

class PointsPill extends StatelessWidget {
  final String label;

  const PointsPill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.pointsSurface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: AppColors.pointsBorder,
          width: AppDimensions.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.pointsIcon, size: 22),
          Text(
            label,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.pointsText,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
