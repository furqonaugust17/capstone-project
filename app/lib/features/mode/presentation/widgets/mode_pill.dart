import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';

class ModePill extends StatelessWidget {
  final String label;
  final String description;
  final String tag;
  final String? imageUrl;
  final IconData fallbackIcon;
  final Color previewColor;
  final VoidCallback onTap;

  const ModePill({
    super.key,
    required this.label,
    required this.description,
    required this.tag,
    required this.fallbackIcon,
    required this.previewColor,
    required this.onTap,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(fallbackIcon, size: 72, color: AppColors.primary);

    return AppCard(
      onTap: onTap,
      width: 340,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          Container(
            width: double.infinity,
            height: 150,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: previewColor,
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            child: imageUrl == null || imageUrl!.isEmpty
                ? fallback
                : Image.network(
                    imageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => fallback,
                  ),
          ),
          Text(label, style: AppTextStyles.headingLarge),
          Text(description, style: AppTextStyles.bodyMedium),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              tag,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
