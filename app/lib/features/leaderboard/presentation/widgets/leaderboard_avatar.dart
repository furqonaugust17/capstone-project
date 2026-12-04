import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_text_styles.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';

/// Round avatar, falling back to the player's initial.
class LeaderboardAvatar extends StatelessWidget {
  final LeaderboardEntryEntity entry;
  final double size;
  final Color borderColor;

  const LeaderboardAvatar({
    super.key,
    required this.entry,
    required this.size,
    this.borderColor = AppColors.secondary,
  });

  @override
  Widget build(BuildContext context) {
    final name = entry.displayName.isNotEmpty
        ? entry.displayName
        : entry.username;
    final initial = Center(
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: AppTextStyles.titleLarge.copyWith(fontSize: size * 0.4),
      ),
    );

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface,
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 4),
      ),
      child: entry.avatarUrl == null
          ? initial
          : Image.network(
              entry.avatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => initial,
            ),
    );
  }
}
