import 'package:flutter/material.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';

class AnimalPill extends StatelessWidget {
  final String label;
  final String? imageUrl;
  final Color tint;
  final double width;
  final VoidCallback onTap;

  const AnimalPill({
    super.key,
    required this.label,
    required this.tint,
    required this.width,
    required this.onTap,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.pets, size: 48, color: AppColors.primary);

    return AppCard(
      onTap: onTap,
      width: width,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 132,
          child: Column(
            spacing: AppSpacing.lg,
            children: [
              Container(
                width: 112,
                height: 112,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: imageUrl == null || imageUrl!.isEmpty
                    ? fallback
                    : Image.network(
                        imageUrl!,
                        width: 76,
                        height: 76,
                        loadingBuilder: (context, child, progress) =>
                            progress == null
                            ? child
                            : const CircularProgressIndicator(),
                        errorBuilder: (context, error, stackTrace) => fallback,
                      ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
