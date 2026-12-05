import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/leaderboard_cubit.dart';
import '../bloc/leaderboard_state.dart';
import '../widgets/leaderboard_item_tile.dart';
import '../widgets/leaderboard_podium.dart';
import '../widgets/my_rank_card.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:app/features/auth/presentation/bloc/auth_state.dart';
import 'package:app/shared/widgets/app_message.dart';
import 'package:app/shared/widgets/custom_app_bar.dart';
import 'package:app/shared/widgets/app_loading.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<LeaderboardCubit>().fetchLiveLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Peringkat'),
      body: SafeArea(
        top: false,
        child: BlocBuilder<LeaderboardCubit, LeaderboardState>(
          builder: (context, state) => switch (state) {
            LeaderboardLoading() => const AppLoading(
              label: 'Memuat peringkat...',
              cards: 2,
              cardHeight: 250,
            ),
            LeaderboardError() => AppMessage.failed(
              title: 'Peringkat belum bisa dibuka',
              onRetry: () =>
                  context.read<LeaderboardCubit>().fetchLiveLeaderboard(),
            ),
            LeaderboardLoaded() when state.liveRankings?.isEmpty ?? true =>
              AppMessage(
                title: 'Papan peringkat masih kosong',
                message: 'Selesaikan satu gambar untuk masuk peringkat.',
                icon: Icons.emoji_events_rounded,
                actionLabel: 'Mulai Menggambar',
                onAction: () => context.push('/choose'),
              ),
            LeaderboardLoaded() => _buildBoard(context, state),
            _ => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }

  Widget _buildBoard(BuildContext context, LeaderboardLoaded state) {
    final rankings = state.liveRankings ?? [];
    final remaining = rankings.skip(3).toList();
    final myRank = state.myRank;
    final authState = context.read<AuthBloc>().state;
    final currentUserId = authState is Authenticated ? authState.user.id : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.screenPaddingX,
        AppSpacing.md,
        AppDimensions.screenPaddingX,
        AppDimensions.screenPaddingBottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xxl,
        children: [
          Expanded(
            flex: 11,
            child: Column(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomCenter,
                    child: LeaderboardPodium(
                      topThree: rankings.take(3).toList(),
                    ),
                  ),
                ),
                if (myRank != null) MyRankCard(myRank: myRank),
              ],
            ),
          ),
          Expanded(
            flex: 9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                const Text(
                  'Daftar Peringkat',
                  style: AppTextStyles.headingMedium,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    itemCount: remaining.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final entry = remaining[index];
                      return LeaderboardItemTile(
                        entry: entry,
                        rank: index + 4,
                        isCurrentUser: entry.userId == currentUserId,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
