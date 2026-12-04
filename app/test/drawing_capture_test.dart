import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/drawing/presentation/controllers/drawing_controller.dart';
import 'package:app/features/drawing/presentation/widgets/drawing_canvas.dart';

import 'support/drawing_harness.dart';
import 'support/screen.dart';

/// Guards the TFLite input: whatever the UI looks like, the captured surface
/// must keep its size, background and stroke style.
/// (Toolbar and header may change; these expectations may not.)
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

  testWidgets('tools keep stroke widths 3, 6, 12 and clearing asks first', (
    tester,
  ) async {
    useScreen(tester, screenSizes.first);
    final controller = DrawingController();
    await tester.pumpWidget(drawingHarness(controller));

    for (final (label, width) in [('Tipis', 3), ('Sedang', 6), ('Tebal', 12)]) {
      await tester.tap(find.text(label));
      await tester.pump();
      expect(controller.brush.strokeWidth, width);
      expect(controller.brush.color, const Color(0xFF000000));
    }

    await tester.dragFrom(const Offset(300, 180), const Offset(80, 40));
    expect(controller.strokes.value, hasLength(1));

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jangan Hapus'));
    await tester.pumpAndSettle();
    expect(controller.strokes.value, hasLength(1));

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya, hapus'));
    await tester.pumpAndSettle();
    expect(controller.strokes.value, isEmpty);

    await tester.pumpWidget(const SizedBox());
  });
}
