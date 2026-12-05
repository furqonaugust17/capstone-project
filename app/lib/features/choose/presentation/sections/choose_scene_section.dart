import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/animal/domain/entities/animal_entity.dart';
import 'package:app/features/animal/presentation/bloc/animal_bloc.dart';
import 'package:app/features/animal/presentation/bloc/animal_event.dart';
import 'package:app/features/animal/presentation/bloc/animal_state.dart';
import 'package:app/features/choose/presentation/widgets/animal_pill.dart';
import 'package:app/shared/widgets/app_message.dart';
import 'package:app/shared/widgets/wavy_dashes.dart';

class ChooseSceneSection extends StatelessWidget {
  const ChooseSceneSection({super.key});

  static const _tints = [
    AppColors.tintBlue,
    AppColors.tintTeal,
    AppColors.tintYellow,
    AppColors.tintGreen,
    AppColors.tintOrange,
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnimalBloc, AnimalState>(
      builder: (context, state) => switch (state) {
        AnimalLoading() => const Center(child: CircularProgressIndicator()),
        AnimalError() => AppMessage(
          message: state.message,
          icon: Icons.cloud_off_rounded,
          onRetry: () => context.read<AnimalBloc>().add(const LoadAnimals()),
        ),
        AnimalLoaded(animals: []) => const AppMessage(
          message: 'Belum ada hewan yang tersedia.',
          icon: Icons.pets_rounded,
        ),
        AnimalLoaded() => _buildAnimals(context, state.animals),
        _ => const SizedBox.shrink(),
      },
    );
  }

  Widget _buildAnimals(BuildContext context, List<AnimalEntity> animals) {
    const gap = 14.0;
    const padding = AppDimensions.screenPaddingX;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.screenPaddingBottom),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Up to five cards share the width; more than that scrolls sideways.
          final columns = math.min(animals.length, 5);
          final width =
              ((constraints.maxWidth - padding * 2 - gap * (columns - 1)) /
                      columns)
                  .clamp(120.0, 190.0);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: padding),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Mau menggambar apa hari ini?',
                    style: AppTextStyles.displayMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const WavyDashes(width: 300),
              const SizedBox(height: AppSpacing.sm),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 226),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: padding,
                      vertical: AppSpacing.sm,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth - padding * 2,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: gap,
                        children: [
                          for (final (index, animal) in animals.indexed)
                            AnimalPill(
                              label: animal.name,
                              imageUrl: animal.thumbnailUrl,
                              tint: _tints[index % _tints.length],
                              width: width,
                              onTap: () => context.push(
                                '/mode',
                                extra: {'animal': animal},
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
