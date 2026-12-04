import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import 'leaderboard_avatar.dart';

class LeaderboardPodium extends StatelessWidget {
  final List<LeaderboardEntryEntity> topThree;

  const LeaderboardPodium({super.key, required this.topThree});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 420,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: AppSpacing.md,
        children: [
          // Second, first, third
          _step(1, 128, AppColors.podiumSecond),
          _step(0, 168, AppColors.podiumFirst),
          _step(2, 104, AppColors.podiumThird),
        ],
      ),
    );
  }

  Widget _step(int index, double height, Color color) {
    if (index >= topThree.length) return const Expanded(child: SizedBox());
    final entry = topThree[index];

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          LeaderboardAvatar(entry: entry, size: 56, borderColor: color),
          Container(
            height: height,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.button),
                bottom: Radius.circular(AppRadius.sm),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    '${index + 1}',
                    style: AppTextStyles.headingLarge.copyWith(fontSize: 28),
                  ),
                  SizedBox(
                    width: 120,
                    child: Text(
                      entry.displayName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyLarge,
                    ),
                  ),
                  Text(
                    NumberFormat('#,###').format(entry.totalScore),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
