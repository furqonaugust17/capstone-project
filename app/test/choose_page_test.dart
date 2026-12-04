import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/animal/domain/entities/animal_entity.dart';
import 'package:app/features/animal/presentation/bloc/animal_bloc.dart';
import 'package:app/features/animal/presentation/bloc/animal_event.dart';
import 'package:app/features/animal/presentation/bloc/animal_state.dart';
import 'package:app/features/choose/presentation/pages/choose_animal_page.dart';
import 'package:app/injection/injection.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeAnimalBloc extends Cubit<AnimalState> implements AnimalBloc {
  _FakeAnimalBloc(super.initialState);

  @override
  void add(AnimalEvent event) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AnimalEntity _animal(String name) => AnimalEntity(
  id: name,
  name: name,
  difficulty: 'EASY',
  drawingTips: const [],
  isActive: true,
  baseScore: 10,
);

void main() {
  final animals = [
    'Lumba-lumba',
    'Ikan',
    'Bebek',
    'Sapi',
    'Kucing',
    'Badak Bercula Satu',
  ].map(_animal).toList();

  setUp(() async {
    await di.reset();
    di.registerFactory<AnimalBloc>(
      () => _FakeAnimalBloc(AnimalLoaded(animals)),
    );
  });

  testFitsAllScreens(
    'choose animal',
    (scale) => testApp(const ChooseAnimalPage(), textScale: scale),
  );
}
