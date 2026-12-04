import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/drawing/presentation/controllers/drawing_controller.dart';
import 'package:app/features/drawing/presentation/widgets/drawing_canvas.dart';

import 'support/drawing_harness.dart';
import 'support/screen.dart';

/// Guards the TFLite input: whatever the UI looks like, the captured surface
/// must keep its size, background and stroke style.
void main() {
  for (final size in screenSizes) {
    testWidgets('capture surface unchanged at $size', (tester) async {
      useScreen(tester, size);
      final controller = DrawingController();
      await tester.pumpWidget(drawingHarness(controller));

      final canvas = find.byType(DrawingCanvas);
      final expected = Size(size.width, size.height - 56);
      expect(tester.getSize(canvas), expected);
      expect(
        tester.widget<DrawingCanvas>(canvas).backgroundColor,
        const Color(0xFFF7F9FC),
      );
      expect(controller.brush.color, const Color(0xFF000000));
      expect(controller.brush.strokeWidth, 6.0);

      final state = tester.state<DrawingCanvasState>(canvas);
      await tester.runAsync(() async {
        final image = (await state.captureImage())!;
        expect(image.width, expected.width * 2);
        expect(image.height, expected.height * 2);
        final bytes = (await image.toByteData())!.buffer.asUint8List();
        expect(bytes.sublist(0, 4), [247, 249, 252, 255]);
      });

      await tester.pumpWidget(const SizedBox()); // stops the focus timer
    });
  }
}
