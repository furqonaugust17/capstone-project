import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';
import 'package:app/shared/widgets/star_row.dart';

class HistoryCard extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String date;
  final double rating;
  final VoidCallback onTap;

  const HistoryCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.date,
    required this.rating,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(
      Icons.image_not_supported_rounded,
      size: 48,
      color: AppColors.starEmpty,
    );

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: imageUrl == null
                  ? fallback
                  : Image.network(
                      imageUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => fallback,
                    ),
            ),
          ),
          Text(
            title,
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
          StarRow(rating: rating),
        ],
      ),
    );
  }
}
