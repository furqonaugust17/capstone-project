import 'package:flutter/material.dart';

import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/features/home/presentation/sections/home_hero_section.dart';
import 'package:app/features/home/presentation/sections/home_menu_section.dart';
import 'package:app/features/home/presentation/widgets/home_profile_widget.dart';

class HomeSceneSection extends StatelessWidget {
  final VoidCallback onStartPressed;

  const HomeSceneSection({super.key, required this.onStartPressed});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenPaddingX,
          AppSpacing.md,
          AppDimensions.screenPaddingX,
          AppDimensions.screenPaddingBottom,
        ),
        child: Column(
          spacing: AppSpacing.md,
          children: [
            const HomeProfileWidget(),
            Expanded(child: HomeHeroSection(onStartPressed: onStartPressed)),
            const HomeMenuSection(),
          ],
        ),
      ),
    );
  }
}
