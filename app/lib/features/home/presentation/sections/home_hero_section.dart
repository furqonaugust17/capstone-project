import 'package:flutter/material.dart';

import 'package:app/core/theme/app_assets.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_shadows.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:app/shared/widgets/wavy_dashes.dart';

/// Mascot, title and start button. Scales down as one block on small screens.
class HomeHeroSection extends StatelessWidget {
  final VoidCallback onStartPressed;

  const HomeHeroSection({super.key, required this.onStartPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            spacing: 44,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.hero),
                  boxShadow: AppShadows.hero,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.hero),
                  child: Image.asset(
                    AppAssets.mascot,
                    width: 180,
                    height: 180,
                    semanticLabel: 'Maskot gajah AniDraw',
                  ),
                ),
              ),
              SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    Text(
                      'AniDraw',
                      style: AppTextStyles.displayLarge.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: WavyDashes(width: 230),
                    ),
                    Text(
                      'Ayo belajar menggambar hewan lucu dengan cara yang '
                      'menyenangkan!',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontSize: 17,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    AppButton(
                      label: 'Mulai Menggambar',
                      icon: Icons.play_arrow_rounded,
                      height: 68,
                      fontSize: 24,
                      expand: true,
                      onPressed: onStartPressed,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
