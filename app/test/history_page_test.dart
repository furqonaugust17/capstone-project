import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app/features/game_session/domain/entities/game_session_entity.dart';
import 'package:app/features/game_session/presentation/bloc/history/history_cubit.dart';
import 'package:app/features/game_session/presentation/pages/history_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeHistoryCubit extends Cubit<HistoryState> implements HistoryCubit {
  _FakeHistoryCubit(super.initialState);

  @override
  Future<void> fetchHistory({bool refresh = false}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final session = GameSessionEntity(
    id: '1',
    predictionLabel: 'Lumba-Lumba',
    confidenceScore: 0.77,
    gameScore: 10,
    drawingDuration: 59,
    startedAt: DateTime(2026, 6, 28),
    finishedAt: DateTime(2026, 6, 28),
    animalName: 'Lumba-lumba Hidung Botol',
  );

  testFitsAllScreens(
    'gallery',
    (scale) => testApp(
      BlocProvider<HistoryCubit>(
        create: (_) => _FakeHistoryCubit(
          HistoryState(
            status: HistoryStatus.success,
            items: List.filled(6, session),
            hasReachedMax: true,
          ),
        ),
        child: const HistoryPage(),
      ),
      textScale: scale,
    ),
  );
}
