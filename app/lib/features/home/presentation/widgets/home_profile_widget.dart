import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_radius.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:app/features/auth/presentation/bloc/auth_event.dart';
import 'package:app/features/auth/presentation/bloc/auth_state.dart';
import 'package:app/shared/widgets/app_card.dart';
import 'package:app/shared/widgets/confirm_dialog.dart';
import 'package:app/shared/widgets/equipped_avatar_widget.dart';
import 'package:app/shared/widgets/points_pill.dart';

/// Home header: profile (opens statistics), points and logout.
class HomeProfileWidget extends StatelessWidget {
  const HomeProfileWidget({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final auth = context.read<AuthBloc>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Mau keluar?',
      message: 'Nanti kamu perlu masuk lagi untuk bermain.',
      cancelLabel: 'Tetap Bermain',
      confirmLabel: 'Ya, keluar',
    );
    if (confirmed) auth.add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! Authenticated) return const SizedBox(height: 60);
        final user = state.user;
        return Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppCard(
                  onTap: () => context.push('/statistics'),
                  radius: AppRadius.xl,
                  height: 60,
                  padding: const EdgeInsets.only(
                    left: AppSpacing.sm,
                    right: AppSpacing.lg,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      EquippedAvatarWidget(
                        size: 42,
                        avatarUrl: user.equippedAvatarUrl ?? user.avatarUrl,
                        frameUrl: user.equippedFrameUrl,
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 180,
                                ),
                                child: Text(
                                  user.displayName ?? user.username,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleLarge.copyWith(
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const Text(
                                'Lihat statistik',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PointsPill(label: '${user.totalPoint} Poin'),
            AppCard(
              onTap: () => _confirmLogout(context),
              radius: AppRadius.button,
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  const Icon(Icons.logout_rounded, color: AppColors.error),
                  Text(
                    'Keluar',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
