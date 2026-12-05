import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:app/core/theme/app_assets.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/shared/widgets/wavy_dashes.dart';

/// Coloured hero panel on the left, scrollable form on the right.
class AuthLayout extends StatelessWidget {
  final Color heroColor;
  final Color onHeroColor;
  final Color waveColor;
  final String heroTitle;
  final String heroSubtitle;
  final Widget form;
  final double formMaxWidth;

  const AuthLayout({
    super.key,
    required this.heroColor,
    required this.onHeroColor,
    required this.waveColor,
    required this.heroTitle,
    required this.heroSubtitle,
    required this.form,
    required this.formMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final heroWidth = math.min(350.0, MediaQuery.sizeOf(context).width * 0.34);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: heroWidth,
          decoration: BoxDecoration(
            color: heroColor,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(AppRadius.hero),
            ),
          ),
          child: SafeArea(
            right: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 270,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.md,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.hero),
                          child: Image.asset(
                            AppAssets.mascot,
                            width: 170,
                            height: 170,
                            semanticLabel: 'Logo AniDraw',
                          ),
                        ),
                        Text(
                          heroTitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.displayMedium.copyWith(
                            color: onHeroColor,
                          ),
                        ),
                        WavyDashes(width: 190, color: waveColor),
                        Text(
                          heroSubtitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: onHeroColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SafeArea(
            left: false,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.md,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: formMaxWidth),
                  child: form,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Belum punya akun? Daftar" style footer.
class AuthSwitchLink extends StatelessWidget {
  final String question;
  final String action;
  final VoidCallback onPressed;

  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: AppTextStyles.bodyMedium),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(
            action,
            style: AppTextStyles.bodyMedium.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
