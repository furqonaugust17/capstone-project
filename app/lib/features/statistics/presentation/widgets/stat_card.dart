import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color tint;
  final Color color;
  final double height;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
    required this.color,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      height: height,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              Text(
                value,
                style: AppTextStyles.displayMedium.copyWith(fontSize: 38),
              ),
              Text(label, style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class WideStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const WideStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Icon(icon, color: AppColors.onTintPurple, size: 32),
              Text(label, style: AppTextStyles.bodyMedium),
              Text(value, style: AppTextStyles.displayMedium),
            ],
          ),
        ),
      ),
    );
  }
}
