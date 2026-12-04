import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/shop/domain/entities/shop_item_entity.dart';

class RarityBadge extends StatelessWidget {
  final ShopRarity rarity;

  const RarityBadge({super.key, required this.rarity});

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (rarity) {
      ShopRarity.COMMON => (
        'Biasa',
        AppColors.rarityCommon,
        AppColors.onRarityCommon,
      ),
      ShopRarity.RARE => ('Langka', AppColors.secondary, AppColors.primaryDark),
      ShopRarity.EPIC => ('Epik', AppColors.tintPurple, AppColors.onRarityEpic),
      ShopRarity.LEGENDARY => (
        'Legendaris',
        AppColors.rarityLegendary,
        AppColors.pointsText,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(color: foreground),
      ),
    );
  }
}
