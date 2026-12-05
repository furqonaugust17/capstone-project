import 'package:flutter/material.dart';

import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/shop/domain/entities/shop_item_entity.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:app/shared/widgets/app_card.dart';
import 'package:app/shared/widgets/item_image.dart';
import 'package:app/shared/widgets/price_label.dart';

import 'rarity_badge.dart';

class ShopItemCard extends StatelessWidget {
  final ShopItemEntity item;
  final int points;
  final bool owned;

  /// Opens the detail page, where the purchase happens.
  final VoidCallback onTap;

  const ShopItemCard({
    super.key,
    required this.item,
    required this.points,
    this.owned = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final missing = item.price - points;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Column(
        spacing: AppSpacing.xs,
        children: [
          Expanded(child: ItemImage(url: item.imageUrl)),
          Text(
            item.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleLarge.copyWith(fontSize: 16),
          ),
          RarityBadge(rarity: item.rarity),
          PriceLabel(price: item.price),
          AppButton(
            label: owned
                ? 'Sudah punya'
                : missing > 0
                ? 'Kurang $missing'
                : 'Beli',
            icon: owned
                ? Icons.check_rounded
                : missing > 0
                ? Icons.lock_rounded
                : null,
            height: 44,
            fontSize: owned || missing > 0 ? 15 : 19,
            expand: true,
            onPressed: owned || missing > 0 ? null : onTap,
          ),
          const SizedBox(height: AppRadius.xs),
        ],
      ),
    );
  }
}
