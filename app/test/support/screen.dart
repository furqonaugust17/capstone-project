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
