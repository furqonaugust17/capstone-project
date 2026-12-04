import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/animal/domain/entities/animal_entity.dart';
import 'package:app/features/drawing/presentation/controllers/drawing_controller.dart';
import 'package:app/shared/widgets/app_button.dart';

import 'support/drawing_harness.dart';
import 'support/screen.dart';

void main() {
  // Scores follow labels.txt: bebek, ikan, kucing, lumba-lumba, sapi.
  const scores = [0.6, 0.05, 0.1, 0.2, 0.05];

  for (final (name, percent) in [
    ('Lumba-lumba', 20.0),
    ('Lumba-Lumba', 20.0),
    ('lumba-lumba', 20.0),
    ('Kucing', 10.0),
    ('kucing', 10.0),
  ]) {
    testWidgets('similarity of $name is its own class score', (tester) async {
      useScreen(tester, screenSizes[2]);
      final classification = FakeClassificationRepository();
      Map<String, dynamic>? result;
      await tester.pumpWidget(
        drawingHarness(
          DrawingController(),
          classification: classification,
          animal: AnimalEntity(
            id: '1',
            name: name,
            difficulty: 'EASY',
            drawingTips: const [],
            isActive: true,
            baseScore: 10,
          ),
          onResult: (extra) => result = extra,
        ),
      );

      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is AppButton && widget.label == 'Selesai',
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump();
      classification.succeed(scores);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(result?['similarityPercent'], closeTo(percent, 1e-9));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
