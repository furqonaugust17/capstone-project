import 'package:flutter/material.dart';

import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';
import 'package:app/shared/widgets/item_image.dart';
import 'package:app/shared/widgets/price_label.dart';

class PurchaseHistoryTile extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String date;
  final int price;

  const PurchaseHistoryTile({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.date,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          SizedBox.square(
            dimension: 60,
            child: ItemImage(
              url: imageUrl,
              fallbackIcon: Icons.shopping_bag_rounded,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleLarge,
                ),
                Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          PriceLabel(price: -price),
        ],
      ),
    );
  }
}
