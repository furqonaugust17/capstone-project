import 'package:flutter/material.dart';
import 'app_colors.dart';

/// The redesign uses solid "chunky" shadows: an offset ledge without blur.
class AppShadows {
  static const card = [
    BoxShadow(color: AppColors.border, offset: Offset(0, 5)),
  ];
  static const primary = [
    BoxShadow(color: AppColors.primaryDark, offset: Offset(0, 5)),
  ];
  static const success = [
    BoxShadow(color: AppColors.successDark, offset: Offset(0, 5)),
  ];
  static const accent = [
    BoxShadow(color: AppColors.accentDark, offset: Offset(0, 5)),
  ];
  static const hero = [
    BoxShadow(color: AppColors.border, offset: Offset(0, 8)),
  ];

  static const soft = BoxShadow(
    color: Color(0x1A000000), // 10% black
    offset: Offset(0, 4),
    blurRadius: 12,
  );
}
