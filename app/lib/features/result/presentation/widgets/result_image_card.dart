import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/shared/widgets/app_card.dart';

class ResultImageCard extends StatelessWidget {
  final String? imageAsset;
  final Uint8List? imageBytes;

  const ResultImageCard({super.key, this.imageAsset, this.imageBytes})
    : assert(
        imageAsset != null || imageBytes != null,
        'Either imageAsset or imageBytes must be provided',
      );

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: SizedBox.expand(
          child: imageBytes != null
              ? Image.memory(
                  imageBytes!,
                  fit: BoxFit.contain,
                  semanticLabel: 'Gambar buatanmu',
                )
              : Image.asset(imageAsset!, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
