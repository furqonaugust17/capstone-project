import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../injection/injection.dart';
import '../../../../shared/widgets/app_button.dart';
import '../bloc/splash_cubit.dart';
import '../bloc/splash_state.dart';
import 'package:app/shared/widgets/wavy_dashes.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di<SplashCubit>()..initializeApp(),
      child: Scaffold(
        body: BlocConsumer<SplashCubit, SplashState>(
          listener: (context, state) {
            if (state is SplashUnauthenticated) {
              context.go('/login');
            } else if (state is SplashReady) {
              context.go('/');
            }
          },
          builder: (context, state) {
            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    spacing: AppSpacing.md,
                    children: [
                      _buildLogo(),
                      Text(
                        'AniDraw',
                        style: AppTextStyles.displayLarge.copyWith(
                          fontSize: 46,
                          color: AppColors.primary,
                        ),
                      ),
                      const WavyDashes(width: 180),
                      if (state is SplashLoading) ...[
                        _buildProgress(),
                        Text(
                          state.statusMessage,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ] else if (state is SplashError) ...[
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                        AppButton(
                          label: 'Coba Lagi',
                          onPressed: () =>
                              context.read<SplashCubit>().initializeApp(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogo() {
    final radius = BorderRadius.circular(AppRadius.hero);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.hero,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          AppAssets.mascot,
          width: 140,
          height: 140,
          semanticLabel: 'Logo AniDraw',
        ),
      ),
    );
  }

  Widget _buildProgress() => Container(
    width: 260,
    height: 18,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.full),
      border: Border.all(
        color: AppColors.border,
        width: AppDimensions.borderWidth,
      ),
    ),
    child: const LinearProgressIndicator(
      backgroundColor: AppColors.surface,
      semanticsLabel: 'Memuat',
    ),
  );
}
