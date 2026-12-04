import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_shadows.dart';

/// Outlined surface with a solid ledge shadow. Sinks slightly when pressed.
class AppCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final double radius;
  final List<BoxShadow> shadows;
  final double? width;
  final double? height;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.color = AppColors.surface,
    this.borderColor = AppColors.border,
    this.radius = AppRadius.xxl,
    this.shadows = AppShadows.card,
    this.width,
    this.height,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius);
    Widget content = Padding(padding: widget.padding, child: widget.child);
    if (widget.onTap != null) {
      content = InkWell(
        onTap: widget.onTap,
        borderRadius: radius,
        focusColor: AppColors.focus.withValues(alpha: 0.25),
        onHighlightChanged: (value) => setState(() => _pressed = value),
        child: content,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: radius,
        border: widget.borderColor == null
            ? null
            : Border.all(
                color: widget.borderColor!,
                width: AppDimensions.borderWidth,
              ),
        boxShadow: widget.shadows,
      ),
      child: Material(type: MaterialType.transparency, child: content),
    );
  }
}
