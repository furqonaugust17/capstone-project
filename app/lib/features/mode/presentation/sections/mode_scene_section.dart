import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/features/animal/domain/entities/animal_entity.dart';
import 'package:app/features/mode/presentation/widgets/mode_pill.dart';

class ModeSceneSection extends StatelessWidget {
  final dynamic selectedAnimal;

  const ModeSceneSection({super.key, this.selectedAnimal});

  @override
  Widget build(BuildContext context) {
    final animal = selectedAnimal is AnimalEntity
        ? selectedAnimal as AnimalEntity
        : null;
    void open(String mode) => context.push(
      '/drawing',
      extra: {'animal': selectedAnimal, 'mode': mode},
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.screenPaddingX,
        AppDimensions.screenPaddingBottom,
        AppDimensions.screenPaddingX,
        AppDimensions.screenPaddingBottom,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 28,
            children: [
              ModePill(
                label: 'Ayo Tebalkan!',
                description: 'Ikuti garis putus-putus',
                tag: 'Lebih mudah',
                imageUrl: animal?.traceImageUrl,
                fallbackIcon: Icons.gesture_rounded,
                previewColor: AppColors.surfaceVariant,
                onTap: () => open('thicken'),
              ),
              ModePill(
                label: 'Gambar Sendiri!',
                description: 'Berkreasi di kanvas kosong',
                tag: 'Lebih menantang',
                imageUrl: animal?.thumbnailUrl,
                fallbackIcon: Icons.brush_rounded,
                previewColor: AppColors.tintCream,
                onTap: () => open('free'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
