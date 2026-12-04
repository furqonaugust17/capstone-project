import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import '../../domain/entities/my_rank_entity.dart';

class MyRankCard extends StatelessWidget {
  final MyRankEntity myRank;

  const MyRankCard({super.key, required this.myRank});

  @override
  Widget build(BuildContext context) {
    final onPrimary = AppTextStyles.bodyLarge.copyWith(
      color: AppColors.textOnPrimary,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: AppColors.textOnPrimary,
          ),
          Expanded(
            child: Text(
              'Kamu peringkat ke-${myRank.rank}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: onPrimary,
            ),
          ),
          Text(
            '${NumberFormat('#,###').format(myRank.totalScore)} Poin',
            style: onPrimary,
          ),
        ],
      ),
    );
  }
}
