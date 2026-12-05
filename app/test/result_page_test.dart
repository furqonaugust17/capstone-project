import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/animal/domain/entities/animal_entity.dart';
import 'package:app/features/game_session/presentation/bloc/submit/submit_game_cubit.dart';
import 'package:app/features/result/presentation/pages/result_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeSubmitCubit extends Cubit<SubmitGameState>
    implements SubmitGameCubit {
  _FakeSubmitCubit() : super(SubmitGameInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _result(double scale) => testApp(
  BlocProvider<SubmitGameCubit>(
    create: (_) => _FakeSubmitCubit(),
    child: const ResultPage(
      similarityPercent: 76.9,
      selectedAnimal: AnimalEntity(
        id: '1',
        name: 'Lumba-lumba',
        difficulty: 'EASY',
        drawingTips: [],
        isActive: true,
        baseScore: 10,
      ),
      duration: 59,
    ),
  ),
  textScale: scale,
);

void main() {
  testFitsAllScreens('result', _result);

  testWidgets('shows the same score text and message', (tester) async {
    useScreen(tester, screenSizes[2]);
    await tester.pumpWidget(_result(1));
    expect(find.text('76,9%'), findsOneWidget);
    expect(find.text('00:59'), findsOneWidget);
    expect(
      find.text('Bagus sekali! Ini terlihat seperti Lumba-lumba!'),
      findsOneWidget,
    );
  });
}
