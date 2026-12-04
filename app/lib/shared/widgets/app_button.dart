import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_shadows.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';

import 'app_card.dart';

enum AppButtonVariant { primary, secondary, success, accent }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final double height;
  final double fontSize;
  final bool isLoading;

  /// Stretch to the parent width. Needs a bounded width.
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.height = 52,
    this.fontSize = 19,
    this.isLoading = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final (background, foreground, shadows) = switch (variant) {
      _ when onPressed == null => (
        AppColors.disabled,
        AppColors.onDisabled,
        const <BoxShadow>[],
      ),
      AppButtonVariant.primary => (
        AppColors.primary,
        AppColors.textOnPrimary,
        AppShadows.primary,
      ),
      AppButtonVariant.secondary => (
        AppColors.surface,
        AppColors.textPrimary,
        AppShadows.card,
      ),
      AppButtonVariant.success => (
        AppColors.success,
        AppColors.textOnPrimary,
        AppShadows.success,
      ),
      AppButtonVariant.accent => (
        AppColors.accent,
        AppColors.textPrimary,
        AppShadows.accent,
      ),
    };

    final content = isLoading
        ? SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 3, color: foreground),
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                if (icon != null) Icon(icon, color: foreground),
                Text(
                  label,
                  style: AppTextStyles.button.copyWith(
                    color: foreground,
                    fontSize: fontSize,
                  ),
                ),
                if (trailingIcon != null) Icon(trailingIcon, color: foreground),
              ],
            ),
          );

    return Semantics(
      button: true,
      enabled: enabled,
      child: AppCard(
        onTap: enabled ? onPressed : null,
        color: background,
        borderColor: null,
        radius: AppRadius.button,
        shadows: shadows,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Center(widthFactor: expand ? null : 1, child: content),
      ),
    );
  }
}
