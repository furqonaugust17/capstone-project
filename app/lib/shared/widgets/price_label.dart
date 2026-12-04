import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';

/// Star icon followed by an amount of points.
class PriceLabel extends StatelessWidget {
  final int price;

  const PriceLabel({super.key, required this.price});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          const Icon(Icons.star_rounded, size: 18, color: AppColors.pointsIcon),
          Text(
            '$price Poin',
            style: AppTextStyles.titleLarge.copyWith(
              fontSize: 17,
              color: AppColors.pointsText,
            ),
          ),
        ],
      ),
    );
  }
}
