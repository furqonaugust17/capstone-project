import 'package:app/core/utils/formatters.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/star_row.dart';

import '../widgets/result_action_buttons.dart';
import '../widgets/result_image_card.dart';
import '../widgets/result_stat_card.dart';

class ResultSceneSection extends StatelessWidget {
  final Uint8List? imageBytes;
  final double? similarityPercent;
  final String? selectedAnimal;
  final int? duration;

  const ResultSceneSection({
    super.key,
    this.imageBytes,
    this.similarityPercent,
    this.selectedAnimal,
    this.duration,
  });

  String _displayAnimalLabel() {
    return selectedAnimal ?? 'Kucing';
  }

  String _fallbackResultImage() {
    return 'assets/images/result/cat_drawing.png';
  }

  double _calculateRating(double similarity, int timeInSeconds) {
    // Similarity weight: Max 2.8 stars
    double baseScore = (similarity / 100.0) * 2.8;

    // Time bonus weight: Max 0.2 stars
    double timeBonus = 0.0;
    if (timeInSeconds <= 15) {
      timeBonus = 0.2;
    } else if (timeInSeconds <= 60) {
      // Scales down linearly from 0.2 to 0.0 between 15 and 60 seconds
      timeBonus = 0.2 - ((timeInSeconds - 15) / 45.0) * 0.2;
    }

    // Clamp total score to [0.0, 3.0]
    return (baseScore + timeBonus).clamp(0.0, 3.0);
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String _getMotivationalMessage(double similarity, String animalLabel) {
    if (similarity >= 80.0) {
      return 'Hebat! Ini adalah $animalLabel yang sempurna!';
    } else if (similarity >= 50.0) {
      return 'Bagus sekali! Ini terlihat seperti $animalLabel!';
    } else if (similarity >= 30.0) {
      return 'Usaha yang bagus! Ayo coba gambar $animalLabel lagi!';
    } else {
      return 'Wah, unik sekali! Tetap semangat menggambar $animalLabel ya!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final similarity = similarityPercent ?? 0.0;
    final seconds = duration ?? 0;

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenPaddingX,
          AppSpacing.md,
          AppDimensions.screenPaddingX,
          AppDimensions.screenPaddingBottom,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xxl,
          children: [
            Expanded(
              flex: 5,
              child: ResultImageCard(
                imageAsset: _fallbackResultImage(),
                imageBytes: imageBytes,
              ),
            ),
            Expanded(
              flex: 6,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 460,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.lg,
                      children: [
                        Text(
                          _getMotivationalMessage(
                            similarity,
                            _displayAnimalLabel(),
                          ),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headingLarge.copyWith(
                            fontSize: 29,
                          ),
                        ),
                        StarRow(
                          rating: _calculateRating(similarity, seconds),
                          size: 58,
                        ),
                        Row(
                          spacing: AppSpacing.md,
                          children: [
                            Expanded(
                              child: ResultStatCard(
                                title: 'Kemiripan',
                                value: formatPercent(similarity),
                                icon: Icons.track_changes_rounded,
                                color: AppColors.tintBlue,
                              ),
                            ),
                            Expanded(
                              child: ResultStatCard(
                                title: 'Waktu',
                                value: _formatDuration(seconds),
                                icon: Icons.timer_outlined,
                                color: AppColors.successTint,
                              ),
                            ),
                          ],
                        ),
                        const ResultActionButtons(),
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
