import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';

/// Loading text above blank cards shaped like the content to come.
class AppLoading extends StatelessWidget {
  final String label;
  final int cards;
  final double cardHeight;

  const AppLoading({
    super.key,
    required this.label,
    required this.cards,
    required this.cardHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenPaddingX,
          AppSpacing.sm,
          AppDimensions.screenPaddingX,
          AppDimensions.screenPaddingBottom,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.lg,
          children: [
            Text(label, style: AppTextStyles.headingMedium),
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) => SizedBox(
                  height: math.min(cardHeight, constraints.maxHeight),
                  child: ExcludeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.lg,
                      children: [
                        for (var i = 0; i < cards; i++)
                          Expanded(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xxl,
                                ),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: AppDimensions.borderWidth,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
