import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';
import '../controllers/drawing_controller.dart';
import '../../domain/entities/brush.dart';

/// Vertical tool strip floating over the left edge of the canvas.
class DrawingToolbar extends StatelessWidget {
  final DrawingController controller;
  final VoidCallback onClear;

  const DrawingToolbar({
    super.key,
    required this.controller,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final brush = controller.brush;

    Widget size(String label, double width, double tolerance, double preview) =>
        _ToolButton(
          label: label,
          selected: (brush.strokeWidth - width).abs() < tolerance,
          selectedColor: AppColors.secondary,
          onTap: () => controller.setBrush(
            controller.brush.copyWith(strokeWidth: width, tool: ToolType.pen),
          ),
          icon: (color) => Container(
            width: preview,
            height: preview,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        );

    return AppCard(
      width: 84,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          _ToolButton(
            label: 'Pensil',
            selected: brush.tool == ToolType.pen,
            onTap: () =>
                controller.setBrush(brush.copyWith(tool: ToolType.pen)),
            icon: (color) => Icon(Icons.edit_rounded, color: color, size: 22),
          ),
          size('Tipis', 3, 1.0, 5),
          size('Sedang', 6, 1.0, 10),
          size('Tebal', 12, 1.5, 17),
          _ToolButton(
            label: 'Hapus',
            selected: false,
            onTap: onClear,
            icon: (color) =>
                Icon(Icons.delete_outline_rounded, color: color, size: 22),
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;
  final Widget Function(Color color) icon;

  const _ToolButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.icon,
    this.selectedColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected && selectedColor == AppColors.primary
        ? AppColors.textOnPrimary
        : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: AppCard(
        onTap: onTap,
        color: selected ? selectedColor : AppColors.surface,
        borderColor: null,
        shadows: const [],
        radius: AppRadius.tile,
        width: 70,
        height: 56,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              SizedBox(height: 24, child: Center(child: icon(foreground))),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
