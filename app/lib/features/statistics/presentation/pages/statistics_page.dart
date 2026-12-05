import 'package:go_router/go_router.dart';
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
import 'package:app/shared/widgets/app_loading.dart';
import 'package:app/core/utils/formatters.dart';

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
    if (minutes > 0) return '$minutes mnt $seconds dtk';
    return '$seconds dtk';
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
            StatisticsLoading() => const AppLoading(
              label: 'Memuat statistik...',
              cards: 3,
              cardHeight: 230,
            ),
            StatisticsError() => AppMessage.failed(
              title: 'Statistik belum bisa dibuka',
              onRetry: () =>
                  context.read<StatisticsCubit>().fetchMyStatistics(),
            ),
            StatisticsLoaded(statistics: final data)
                when data.totalGames == 0 =>
              AppMessage(
                title: 'Belum ada permainan',
                message: 'Mainkan satu gambar, angkamu muncul di sini.',
                icon: Icons.bar_chart_rounded,
                actionLabel: 'Mulai Menggambar',
                onAction: () => context.push('/choose'),
              ),
            StatisticsLoaded() => _buildStatistics(context, state.statistics),
            _ => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }

  Widget _buildStatistics(BuildContext context, UserStatisticEntity data) {
    final figures = [
      (
        Icons.sports_esports_rounded,
        '${data.totalGames}',
        'Permainan',
        AppColors.primary,
      ),
      (
        Icons.emoji_events_rounded,
        formatNumber(data.highestScore),
        'Skor tertinggi',
        AppColors.onTintOrange,
      ),
      (
        Icons.track_changes_rounded,
        '${(data.averageFocus * 100).toStringAsFixed(0)}%',
        'Fokus',
        AppColors.success,
      ),
      (
        Icons.timer_outlined,
        _formatDrawingTime(data.totalDrawingTime),
        'Waktu bermain',
        AppColors.onTintPurple,
      ),
    ];

    Widget row(int from) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          for (final (icon, value, label, color) in figures.sublist(
            from,
            from + 2,
          ))
            Expanded(
              child: StatCard(
                icon: icon,
                value: value,
                label: label,
                color: color,
              ),
            ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        onRefresh: () => context.read<StatisticsCubit>().fetchMyStatistics(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: constraints.maxHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPaddingX,
                AppSpacing.sm,
                AppDimensions.screenPaddingX,
                AppDimensions.screenPaddingBottom,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [
                  Expanded(
                    flex: 2,
                    child: HeroStatCard(
                      value: formatNumber(data.totalScore),
                      label: 'Total skor',
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      spacing: AppSpacing.lg,
                      children: [row(0), row(2)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
