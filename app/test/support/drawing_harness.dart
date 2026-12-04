import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/theme/app_theme.dart';
import 'package:app/features/animal/domain/entities/animal_entity.dart';
import 'package:app/features/classification/domain/entities/prediction_entity.dart';
import 'package:app/features/classification/domain/repositories/classification_repository.dart';
import 'package:app/features/classification/domain/usecases/classify_sketch_usecase.dart';
import 'package:app/features/classification/presentation/bloc/classification_bloc.dart';
import 'package:app/features/drawing/domain/entities/stroke.dart';
import 'package:app/features/drawing/domain/repositories/drawing_repository.dart';
import 'package:app/features/drawing/domain/usecases/clear_drawing_usecase.dart';
import 'package:app/features/drawing/domain/usecases/load_drawing_usecase.dart';
import 'package:app/features/drawing/domain/usecases/save_drawing_usecase.dart';
import 'package:app/features/drawing/presentation/bloc/drawing_cubit.dart';
import 'package:app/features/drawing/presentation/controllers/drawing_controller.dart';
import 'package:app/features/drawing/presentation/pages/drawing_page.dart';

class _FakeDrawingRepository implements DrawingRepository {
  @override
  Future<void> saveDrawing(List<Stroke> strokes, {String? id}) async {}
  @override
  Future<List<Stroke>> loadDrawing({String? id}) async => [];
  @override
  Future<void> clearDrawing({String? id}) async {}
}

/// Counts classifications; each one stays pending until [fail] is called.
class FakeClassificationRepository implements ClassificationRepository {
  final pending = <Completer<PredictionEntity>>[];

  void fail() => pending.last.completeError(Exception('gagal'));

  void succeed(List<double> scores) => pending.last.complete(
    PredictionEntity(
      label: 'bebek',
      confidence: scores.reduce(math.max),
      rawScores: scores,
      inferenceDuration: Duration.zero,
    ),
  );

  @override
  Future<void> warmUpModel() async {}
  @override
  Future<PredictionEntity> classifySketch(
    Uint8List imageBytes, {
    bool? forceGrayscale,
    bool isRawRgba = false,
    int? width,
    int? height,
  }) {
    pending.add(Completer());
    return pending.last.future;
  }
}

Widget drawingHarness(
  DrawingController controller, {
  double textScale = 1,
  FakeClassificationRepository? classification,
  AnimalEntity? animal,
  void Function(Map<String, dynamic> extra)? onResult,
}) {
  final repository = _FakeDrawingRepository();
  final page = MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => DrawingCubit(
          controller: controller,
          saveUseCase: SaveDrawingUseCase(repository),
          loadUseCase: LoadDrawingUseCase(repository),
          clearUseCase: ClearDrawingUseCase(repository),
        ),
      ),
      BlocProvider(
        create: (_) => ClassificationBloc(
          ClassifySketchUseCase(
            classification ?? FakeClassificationRepository(),
          ),
        ),
      ),
    ],
    child: DrawingPage(selectedAnimalEntity: animal, drawingMode: 'free'),
  );

  return MaterialApp.router(
    theme: AppTheme.light(),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: app!,
    ),
    routerConfig: GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => page),
        GoRoute(
          path: '/result',
          builder: (context, state) {
            onResult?.call(state.extra! as Map<String, dynamic>);
            return const SizedBox();
          },
        ),
      ],
    ),
  );
}
