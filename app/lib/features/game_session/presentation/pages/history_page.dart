import 'package:app/features/game_session/domain/entities/game_session_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import '../widgets/history_card.dart';
import '../bloc/history/history_cubit.dart';

import 'package:app/shared/widgets/app_message.dart';
import 'package:app/shared/widgets/custom_app_bar.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<HistoryCubit>().fetchHistory(refresh: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<HistoryCubit>().fetchHistory();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll - 200);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Galeri Gambarmu'),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state.status == HistoryStatus.loading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == HistoryStatus.error && state.items.isEmpty) {
            return AppMessage(
              message: 'Gagal memuat riwayat: ${state.errorMessage}',
              icon: Icons.cloud_off_rounded,
              onRetry: () =>
                  context.read<HistoryCubit>().fetchHistory(refresh: true),
            );
          }

          if (state.status == HistoryStatus.success && state.items.isEmpty) {
            return const AppMessage(
              message: 'Belum ada riwayat bermain.',
              icon: Icons.photo_rounded,
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<HistoryCubit>().fetchHistory(refresh: true),
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPaddingX,
                AppSpacing.md,
                AppDimensions.screenPaddingX,
                AppDimensions.screenPaddingBottom,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                mainAxisExtent: 240,
                mainAxisSpacing: AppSpacing.lg,
                crossAxisSpacing: AppSpacing.lg,
              ),
              itemCount: state.hasReachedMax
                  ? state.items.length
                  : state.items.length + 1,
              itemBuilder: (context, index) {
                if (index >= state.items.length) {
                  return const Center(child: CircularProgressIndicator());
                }

                final item = state.items[index];
                return _buildHistoryCard(context, item);
              },
            ),
          );
        },
      ),
    );
  }

  double _calculateRating(double similarity, int timeInSeconds) {
    double baseScore = (similarity / 100.0) * 2.8;

    double timeBonus = 0.0;
    if (timeInSeconds <= 15) {
      timeBonus = 0.2;
    } else if (timeInSeconds <= 60) {
      timeBonus = 0.2 - ((timeInSeconds - 15) / 45.0) * 0.2;
    }

    return (baseScore + timeBonus).clamp(0.0, 3.0);
  }

  Widget _buildHistoryCard(BuildContext context, GameSessionEntity item) {
    return HistoryCard(
      imageUrl: item.imageUrl,
      title: item.animalName ?? 'Hewan',
      date: DateFormat('dd MMMM yyyy').format(item.startedAt.toLocal()),
      rating: _calculateRating(
        item.confidenceScore * 100,
        item.drawingDuration,
      ),
      onTap: () => context.push('/history/${item.id}'),
    );
  }
}
