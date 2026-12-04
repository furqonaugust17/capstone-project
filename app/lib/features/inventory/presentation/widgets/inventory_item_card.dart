import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/inventory/domain/entities/user_inventory_entity.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:app/shared/widgets/app_card.dart';
import 'package:app/shared/widgets/item_image.dart';

class InventoryItemCard extends StatelessWidget {
  final UserInventoryEntity item;
  final bool isEquipped;
  final VoidCallback onPressed;

  const InventoryItemCard({
    super.key,
    required this.item,
    required this.isEquipped,
    required this.onPressed,
  });

  String get _categoryLabel => switch (item.category.toLowerCase()) {
    'avatar' => 'Avatar',
    'frame' => 'Bingkai',
    'sticker' => 'Stiker',
    'theme' => 'Tema',
    _ => item.category,
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: isEquipped ? AppColors.primary : AppColors.border,
      padding: const EdgeInsets.all(10),
      child: Column(
        spacing: AppSpacing.xs,
        children: [
          Expanded(child: ItemImage(url: item.itemImageUrl)),
          Text(
            item.itemName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleLarge.copyWith(fontSize: 16),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              _categoryLabel,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: 2),
          AppButton(
            label: isEquipped ? 'Lepas' : 'Gunakan',
            variant: isEquipped
                ? AppButtonVariant.secondary
                : AppButtonVariant.primary,
            height: 44,
            expand: true,
            onPressed: onPressed,
          ),
          const SizedBox(height: AppRadius.xs),
        ],
      ),
    );
  }
}
