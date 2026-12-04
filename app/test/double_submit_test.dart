import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/drawing/presentation/controllers/drawing_controller.dart';
import 'package:app/shared/widgets/app_button.dart';

import 'support/drawing_harness.dart';
import 'support/screen.dart';

void main() {
  testWidgets('tapping Selesai repeatedly classifies once', (tester) async {
    useScreen(tester, screenSizes[2]);
    final classification = FakeClassificationRepository();
    await tester.pumpWidget(
      drawingHarness(DrawingController(), classification: classification),
    );

    final finish = find.byWidgetPredicate(
      (widget) => widget is AppButton && widget.label == 'Selesai',
    );

    // Image capture runs on the real event loop.
    Future<void> capture() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump();
    }

    // Twice before the capture finishes, then again while classifying.
    await tester.tap(finish);
    await tester.tap(finish);
    await capture();
    await tester.tap(finish, warnIfMissed: false);
    await capture();
    expect(classification.pending, hasLength(1));

    // A failure must unlock the button again.
    classification.fail();
    await capture();
    await tester.tap(finish);
    await capture();
    expect(classification.pending, hasLength(2));

    await tester.pumpWidget(const SizedBox());
  });
}
