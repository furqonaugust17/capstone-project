import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app/core/theme/app_theme.dart';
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

class _FakeClassificationRepository implements ClassificationRepository {
  @override
  Future<void> warmUpModel() async {}
  @override
  Future<PredictionEntity> classifySketch(
    Uint8List imageBytes, {
    bool? forceGrayscale,
    bool isRawRgba = false,
    int? width,
    int? height,
  }) => throw UnimplementedError();
}

Widget drawingHarness(DrawingController controller, {double textScale = 1}) {
  final repository = _FakeDrawingRepository();
  return MaterialApp(
    theme: AppTheme.light(),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: app!,
    ),
    home: MultiBlocProvider(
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
            ClassifySketchUseCase(_FakeClassificationRepository()),
          ),
        ),
      ],
      child: const DrawingPage(drawingMode: 'free'),
    ),
  );
}
