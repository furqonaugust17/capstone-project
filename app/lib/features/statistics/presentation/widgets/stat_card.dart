import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';
import 'package:app/shared/widgets/wavy_dashes.dart';

/// A small figure: icon and label above the value.
class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Icon(icon, color: color),
                  Text(label, style: AppTextStyles.bodyMedium),
                ],
              ),
              Text(
                value,
                style: AppTextStyles.displayMedium.copyWith(fontSize: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The one figure that stands out on the statistics screen.
class HeroStatCard extends StatelessWidget {
  final String value;
  final String label;

  const HeroStatCard({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              const Icon(Icons.star_rounded, size: 48, color: AppColors.accent),
              Text(
                value,
                style: AppTextStyles.displayLarge.copyWith(
                  fontSize: 68,
                  color: AppColors.textOnPrimary,
                ),
              ),
              const WavyDashes(width: 200, color: AppColors.accent),
              Text(
                label,
                style: AppTextStyles.titleLarge.copyWith(
                  fontSize: 20,
                  color: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
