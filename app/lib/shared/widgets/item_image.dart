import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';

/// Shop or inventory artwork on a soft background, filling its parent.
class ItemImage extends StatelessWidget {
  final String? url;
  final IconData fallbackIcon;

  const ItemImage({
    super.key,
    required this.url,
    this.fallbackIcon = Icons.image_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(fallbackIcon, size: 40, color: AppColors.starEmpty);

    return Container(
      width: double.infinity,
      height: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.itemSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: url == null
          ? fallback
          : Image.network(
              url!,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}
