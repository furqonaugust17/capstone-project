import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';

class ShopShortcutCard extends StatelessWidget {
  final VoidCallback onTap;

  const ShopShortcutCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      color: AppColors.background,
      borderColor: AppColors.borderDashed,
      shadows: const [],
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              const Icon(
                Icons.storefront_rounded,
                size: 36,
                color: AppColors.primaryDark,
              ),
              Text(
                'Cari item di Toko',
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
