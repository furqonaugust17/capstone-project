import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app/features/game_session/domain/entities/game_session_entity.dart';
import 'package:app/features/game_session/presentation/bloc/detail/session_detail_cubit.dart';
import 'package:app/features/game_session/presentation/pages/session_detail_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeDetailCubit extends Cubit<SessionDetailState>
    implements SessionDetailCubit {
  _FakeDetailCubit(super.initialState);

  @override
  Future<void> fetchDetail(String id) async {}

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
    animalName: 'Lumba-lumba Hidung Botol yang Panjang',
  );

  testFitsAllScreens(
    'session detail',
    (scale) => testApp(
      BlocProvider<SessionDetailCubit>(
        create: (_) => _FakeDetailCubit(SessionDetailSuccess(session: session)),
        child: const SessionDetailPage(sessionId: '1'),
      ),
      textScale: scale,
    ),
  );
}
