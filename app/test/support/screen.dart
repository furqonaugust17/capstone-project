import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Landscape sizes every screen must survive without overflowing.
const screenSizes = [
  Size(568, 320),
  Size(640, 360),
  Size(932, 430),
  Size(1280, 800),
];

void useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Fails on any layout overflow at every size, with normal and large text.
void testFitsAllScreens(String name, Widget Function(double textScale) build) {
  for (final size in screenSizes) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('$name fits $size at text scale $textScale', (tester) async {
        useScreen(tester, size);
        await tester.pumpWidget(build(textScale));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
