import 'package:flutter/material.dart';

import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/app_card.dart';

class HomeMenuTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color tint;
  final Color color;
  final VoidCallback onTap;

  const HomeMenuTile({
    super.key,
    required this.label,
    required this.icon,
    required this.tint,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      height: MediaQuery.sizeOf(context).height < 380 ? 64 : 76,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                ),
                child: Icon(icon, color: color),
              ),
              Text(label, style: AppTextStyles.titleLarge),
            ],
          ),
        ),
      ),
    );
  }
}
