import 'package:flutter/material.dart';

import 'package:app/features/drawing/presentation/widgets/drawing_example_dialog.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

void main() {
  final longText =
      'Gunakan bentuk melengkung seperti pisang untuk badannya. ' * 3;

  testFitsAllScreens(
    'example dialog',
    (scale) => testApp(
      Scaffold(
        body: DrawingExampleDialog(
          funFact: longText,
          drawingTips: List.filled(5, longText),
        ),
      ),
      textScale: scale,
    ),
  );
}
