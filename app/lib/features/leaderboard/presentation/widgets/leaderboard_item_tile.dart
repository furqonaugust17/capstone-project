import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import 'leaderboard_avatar.dart';

class LeaderboardItemTile extends StatelessWidget {
  final LeaderboardEntryEntity entry;
  final int rank;
  final bool isCurrentUser;

  const LeaderboardItemTile({
    super.key,
    required this.entry,
    required this.rank,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.button,
      borderColor: isCurrentUser ? AppColors.primary : AppColors.border,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Text('#$rank', style: AppTextStyles.titleLarge),
          LeaderboardAvatar(entry: entry, size: 42),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCurrentUser
                      ? '${entry.displayName} (Kamu)'
                      : entry.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyLarge,
                ),
                Text(
                  '${NumberFormat('#,###').format(entry.totalScore)} Poin',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
