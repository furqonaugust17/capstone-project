import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:app/shared/widgets/app_icon_button.dart';

class DrawingExampleDialog extends StatelessWidget {
  final String? imagePath;
  final String? funFact;
  final List<String>? drawingTips;

  const DrawingExampleDialog({
    super.key,
    this.imagePath,
    this.funFact,
    this.drawingTips,
  });

  static const _defaultTips = [
    'Perhatikan bentuk dasar hewan dari gambar di samping.',
    'Gunakan alat pensil untuk menggambar kerangka secara perlahan.',
    'Jika ada kesalahan, tekan Hapus lalu coba lagi.',
  ];

  @override
  Widget build(BuildContext context) {
    // Gunakan tips dinamis, atau fallback ke tips default jika kosong
    final tips = (drawingTips != null && drawingTips!.isNotEmpty)
        ? drawingTips!
        : _defaultTips;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.md,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.dialog),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 868, maxHeight: 390),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            spacing: AppSpacing.md,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Lihat Contoh',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headingLarge,
                    ),
                  ),
                  AppIconButton(
                    icon: Icons.close_rounded,
                    label: 'Tutup',
                    size: 46,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    Expanded(flex: 5, child: _buildImage()),
                    Expanded(flex: 7, child: _buildTips(tips)),
                    Expanded(
                      flex: 4,
                      child: Column(
                        spacing: AppSpacing.md,
                        children: [
                          Expanded(child: _buildFunFact()),
                          AppButton(
                            label: 'Lanjut Gambar!',
                            trailingIcon: Icons.arrow_forward_rounded,
                            expand: true,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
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

  Widget _panel(Color color, Widget child) => Container(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );

  Widget _buildImage() {
    const fallback = Icon(
      Icons.image_rounded,
      size: 80,
      color: AppColors.starEmpty,
    );
    final path = imagePath;
    Widget error(BuildContext _, Object _, StackTrace? _) => fallback;

    return _panel(
      AppColors.surfaceVariant,
      path == null
          ? fallback
          : path.startsWith('http')
          ? Image.network(path, fit: BoxFit.contain, errorBuilder: error)
          : Image.asset(path, fit: BoxFit.contain, errorBuilder: error),
    );
  }

  Widget _buildTips(List<String> tips) => _panel(
    AppColors.background,
    SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(
            'Cara Menggambar',
            style: AppTextStyles.headingMedium.copyWith(
              color: AppColors.primaryDark,
            ),
          ),
          for (final (index, tip) in tips.indexed) _buildStep(index + 1, tip),
        ],
      ),
    ),
  );

  Widget _buildStep(int number, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      CircleAvatar(
        radius: 13,
        backgroundColor: AppColors.primary,
        child: Text(
          '$number',
          style: AppTextStyles.caption.copyWith(color: AppColors.textOnPrimary),
        ),
      ),
      Expanded(
        child: Text(
          text,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
    ],
  );

  Widget _buildFunFact() => _panel(
    AppColors.pointsSurface,
    SizedBox.expand(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                const Icon(
                  Icons.lightbulb_rounded,
                  size: 20,
                  color: AppColors.pointsText,
                ),
                Expanded(
                  child: Text(
                    'Tahukah kamu?',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.pointsText,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              funFact ??
                  'Hewan ini sangat unik dan memiliki ciri khas yang menarik!',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
