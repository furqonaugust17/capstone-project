import 'package:app/features/drawing/presentation/controllers/drawing_controller.dart';

import 'support/drawing_harness.dart';
import 'support/screen.dart';

void main() {
  testFitsAllScreens(
    'drawing',
    (scale) => drawingHarness(DrawingController(), textScale: scale),
  );
}
