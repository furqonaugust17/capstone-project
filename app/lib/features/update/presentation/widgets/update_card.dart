import 'package:flutter/material.dart';

import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:app/shared/widgets/app_card.dart';

import '../cubit/update_cubit.dart';

class UpdateCard extends StatelessWidget {
  final UpdateOffered state;
  final VoidCallback onInstall;
  final VoidCallback onLater;

  const UpdateCard({
    super.key,
    required this.state,
    required this.onInstall,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context) {
    final release = state.update.release;
    final progress = state.progress;
    final isMandatory = state.update.isMandatory;
    final size = (release.sizeBytes / (1024 * 1024)).toStringAsFixed(0);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const Text(
                  'Ada versi baru!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headingLarge,
                ),
                Text(
                  isMandatory
                      ? 'Minta bantuan Ayah atau Bunda. AniDraw perlu '
                            'diperbarui sebelum dipakai lagi.'
                      : 'Minta bantuan Ayah atau Bunda untuk memperbarui.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium,
                ),
                Text(
                  [
                    'Versi ${release.versionName} ($size MB)',
                    for (final note in release.notes) '• $note',
                  ].join('\n'),
                  style: AppTextStyles.bodyLarge,
                ),
                if (state.error != null)
                  Text(
                    state.error!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (progress != null) ...[
                  LinearProgressIndicator(value: progress, minHeight: 12),
                  Text(
                    'Mengunduh ${(progress * 100).floor()}%',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption,
                  ),
                ] else
                  Row(
                    spacing: AppSpacing.md,
                    children: [
                      if (!isMandatory)
                        Expanded(
                          child: AppButton(
                            label: 'Nanti',
                            variant: AppButtonVariant.secondary,
                            expand: true,
                            onPressed: onLater,
                          ),
                        ),
                      Expanded(
                        child: AppButton(
                          label: 'Perbarui',
                          expand: true,
                          onPressed: onInstall,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
