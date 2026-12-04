import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/features/home/presentation/widgets/home_menu_tile.dart';

class HomeMenuSection extends StatelessWidget {
  const HomeMenuSection({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        'Galeri',
        '/history',
        Icons.photo_rounded,
        AppColors.secondary,
        AppColors.primary,
      ),
      (
        'Peringkat',
        '/leaderboard',
        Icons.emoji_events_rounded,
        AppColors.tintYellow,
        AppColors.onTintYellow,
      ),
      (
        'Inventaris',
        '/inventory',
        Icons.inventory_2_rounded,
        AppColors.tintPurple,
        AppColors.onTintPurple,
      ),
      (
        'Toko',
        '/shop',
        Icons.storefront_rounded,
        AppColors.tintOrange,
        AppColors.onTintOrange,
      ),
    ];

    return Row(
      spacing: AppSpacing.lg,
      children: [
        for (final (label, route, icon, tint, color) in items)
          Expanded(
            child: HomeMenuTile(
              label: label,
              icon: icon,
              tint: tint,
              color: color,
              onTap: () => context.push(route),
            ),
          ),
      ],
    );
  }
}
