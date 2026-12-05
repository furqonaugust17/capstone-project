import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:app/shared/widgets/wavy_dashes.dart';

/// Empty or error state in a dashed box, with an optional next step.
class AppMessage extends StatelessWidget {
  final String? title;
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppMessage({
    super.key,
    this.title,
    required this.message,
    this.icon = Icons.inbox_rounded,
    this.onRetry,
    this.actionLabel,
    this.onAction,
  });

  /// A screen whose data could not be loaded.
  const AppMessage.failed({
    super.key,
    required String this.title,
    required VoidCallback this.onRetry,
  }) : message = 'Periksa internetmu, lalu coba lagi.',
       icon = Icons.cloud_off_rounded,
       actionLabel = null,
       onAction = null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.screenPaddingX,
        AppSpacing.sm,
        AppDimensions.screenPaddingX,
        AppDimensions.screenPaddingBottom,
      ),
      child: CustomPaint(
        painter: const _DashedBorderPainter(),
        child: SizedBox.expand(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [
                  Icon(icon, size: 48, color: AppColors.primary),
                  if (title != null)
                    Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headingLarge,
                    ),
                  const WavyDashes(width: 160),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium,
                  ),
                  if (onRetry != null)
                    AppButton(label: 'Coba Lagi', onPressed: onRetry),
                  if (actionLabel != null)
                    AppButton(label: actionLabel!, onPressed: onAction),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    drawDashedPath(
      canvas,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(AppDimensions.borderWidth / 2),
          const Radius.circular(AppRadius.xxl),
        ),
      ),
      Paint()
        ..color = AppColors.borderDashed
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppDimensions.borderWidth,
      dash: 9,
      gap: 6,
    );
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}
