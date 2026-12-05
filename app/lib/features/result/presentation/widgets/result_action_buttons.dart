import 'package:flutter/material.dart';

import 'package:app/core/theme/app_spacing.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:go_router/go_router.dart';

class ResultActionButtons extends StatelessWidget {
  const ResultActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: AppButton(
            label: 'Kembali',
            icon: Icons.list_rounded,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: () => context.go('/choose'),
          ),
        ),
        Expanded(
          child: AppButton(
            label: 'Berikutnya',
            trailingIcon: Icons.arrow_forward_rounded,
            expand: true,
            onPressed: () => context.go('/choose'),
          ),
        ),
      ],
    );
  }
}
