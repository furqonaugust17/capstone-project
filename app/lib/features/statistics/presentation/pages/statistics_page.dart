import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:app/features/auth/presentation/bloc/auth_state.dart';
import 'package:app/features/statistics/domain/entities/user_statistic_entity.dart';
import 'package:app/features/statistics/presentation/widgets/stat_card.dart';
import 'package:app/shared/widgets/app_message.dart';
import 'package:app/shared/widgets/points_pill.dart';
import 'package:app/shared/widgets/custom_app_bar.dart';
import 'package:app/features/statistics/presentation/bloc/statistics_cubit.dart';
import 'package:app/features/statistics/presentation/bloc/statistics_state.dart';
import 'package:app/injection/injection.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di<StatisticsCubit>()..fetchMyStatistics(),
      child: const StatisticsView(),
    );
  }
}

class StatisticsView extends StatelessWidget {
  const StatisticsView({super.key});

  String _formatDrawingTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes > 0) return '$minutes menit $seconds detik';
    return '$seconds detik';
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Statistik Saya',
        actions: [
          if (authState is Authenticated)
            PointsPill(label: '${authState.user.totalPoint} Poin'),
        ],
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<StatisticsCubit, StatisticsState>(
          builder: (context, state) => switch (state) {
            StatisticsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            StatisticsError() => AppMessage(
              message: state.message,
              icon: Icons.cloud_off_rounded,
              onRetry: () =>
                  context.read<StatisticsCubit>().fetchMyStatistics(),
            ),
            StatisticsLoaded() => _buildStatistics(context, state.statistics),
            _ => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }

  Widget _buildStatistics(BuildContext context, UserStatisticEntity data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Leave room for the wide card below; scroll when even 130 is too tall.
        final cardHeight = (constraints.maxHeight - 140).clamp(130.0, 190.0);
        return RefreshIndicator(
          onRefresh: () => context.read<StatisticsCubit>().fetchMyStatistics(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.screenPaddingX,
              AppSpacing.md,
              AppDimensions.screenPaddingX,
              AppDimensions.screenPaddingBottom,
            ),
            children: [
              Row(
                spacing: AppSpacing.lg,
                children: [
                  for (final (icon, value, label, tint, color) in [
                    (
                      Icons.sports_esports_rounded,
                      '${data.totalGames}',
                      'Permainan',
                      AppColors.secondary,
                      AppColors.primary,
                    ),
                    (
                      Icons.star_rounded,
                      '${data.totalScore}',
                      'Total skor',
                      AppColors.tintYellow,
                      AppColors.onTintYellow,
                    ),
                    (
                      Icons.emoji_events_rounded,
                      '${data.highestScore}',
                      'Skor tertinggi',
                      AppColors.tintOrange,
                      AppColors.onTintOrange,
                    ),
                    (
                      Icons.track_changes_rounded,
                      '${(data.averageFocus * 100).toStringAsFixed(0)}%',
                      'Fokus',
                      AppColors.successTint,
                      AppColors.success,
                    ),
                  ])
                    Expanded(
                      child: StatCard(
                        icon: icon,
                        value: value,
                        label: label,
                        tint: tint,
                        color: color,
                        height: cardHeight,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              WideStatCard(
                icon: Icons.timer_outlined,
                label: 'Waktu bermain',
                value: _formatDrawingTime(data.totalDrawingTime),
              ),
            ],
          ),
        );
      },
    );
  }
}
