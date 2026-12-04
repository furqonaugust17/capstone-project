import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';

import 'app_card.dart';

/// Square outlined icon button (back, close).
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final double size;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.textPrimary,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: AppCard(
          onTap: onPressed,
          radius: AppRadius.button,
          width: size,
          height: size,
          child: Icon(icon, color: color),
        ),
      ),
    );
  }
}
