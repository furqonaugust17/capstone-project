import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app/features/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import 'package:app/features/leaderboard/domain/entities/my_rank_entity.dart';
import 'package:app/features/leaderboard/presentation/bloc/leaderboard_cubit.dart';
import 'package:app/features/leaderboard/presentation/bloc/leaderboard_state.dart';
import 'package:app/features/leaderboard/presentation/pages/leaderboard_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeLeaderboardCubit extends Cubit<LeaderboardState>
    implements LeaderboardCubit {
  _FakeLeaderboardCubit(super.initialState);

  @override
  Future<void> fetchLiveLeaderboard({int limit = 100}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final rankings = List.generate(
    8,
    (i) => LeaderboardEntryEntity(
      userId: '$i',
      totalScore: 1234567 - i,
      totalGames: 3,
      username: 'player$i',
      displayName: 'Pemain Dengan Nama Panjang $i',
    ),
  );

  testFitsAllScreens(
    'leaderboard',
    (scale) => testApp(
      BlocProvider<LeaderboardCubit>(
        create: (_) => _FakeLeaderboardCubit(
          LeaderboardLoaded(
            liveRankings: rankings,
            myRank: const MyRankEntity(
              rank: 128,
              totalScore: 1234567,
              totalGames: 3,
            ),
          ),
        ),
        child: const LeaderboardPage(),
      ),
      textScale: scale,
    ),
  );
}
