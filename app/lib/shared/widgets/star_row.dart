import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import 'package:app/core/theme/app_colors.dart';

/// Read-only rating out of three stars; fractions are drawn as partial stars.
class StarRow extends StatelessWidget {
  final double rating;
  final double size;

  const StarRow({super.key, required this.rating, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${rating.toStringAsFixed(1)} dari 3 bintang',
      child: RatingBarIndicator(
        rating: rating,
        itemCount: 3,
        itemSize: size,
        unratedColor: AppColors.starEmpty.withValues(alpha: 0.35),
        itemBuilder: (context, _) =>
            const Icon(Icons.star_rounded, color: AppColors.star),
      ),
    );
  }
}
