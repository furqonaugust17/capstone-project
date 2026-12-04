import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';

import 'app_card.dart';

/// Single-choice row of chips. Scrolls sideways when it does not fit.
class FilterTabs<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final double minWidth;

  const FilterTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.minWidth = 100,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        spacing: 10,
        children: [
          for (final (value, label) in options)
            _chip(value, label, value == selected),
        ],
      ),
    );
  }

  Widget _chip(T value, String label, bool active) {
    final foreground = active ? AppColors.textOnPrimary : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: active,
      child: AppCard(
        onTap: () => onSelected(value),
        color: active ? AppColors.primary : AppColors.surface,
        borderColor: active ? AppColors.primary : AppColors.border,
        radius: AppRadius.tile,
        shadows: const [],
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth - 30),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              if (active)
                Icon(Icons.check_rounded, size: 18, color: foreground),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
