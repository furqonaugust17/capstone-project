import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/statistics/domain/entities/user_statistic_entity.dart';
import 'package:app/features/statistics/presentation/bloc/statistics_cubit.dart';
import 'package:app/features/statistics/presentation/bloc/statistics_state.dart';
import 'package:app/features/statistics/presentation/pages/statistics_page.dart';
import 'package:app/injection/injection.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeStatisticsCubit extends Cubit<StatisticsState>
    implements StatisticsCubit {
  _FakeStatisticsCubit(super.initialState);

  @override
  Future<void> fetchMyStatistics() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() async {
    await di.reset();
    di.registerFactory<StatisticsCubit>(
      () => _FakeStatisticsCubit(
        StatisticsLoaded(
          UserStatisticEntity(
            userId: '1',
            totalGames: 16,
            totalScore: 1234567,
            highestScore: 133,
            averageFocus: 0.42,
            totalDrawingTime: 98765,
            updatedAt: DateTime(2026),
          ),
        ),
      ),
    );
  });

  testFitsAllScreens(
    'statistics',
    (scale) => testApp(const StatisticsPage(), textScale: scale),
  );
}
