import 'package:app/features/mode/presentation/pages/mode_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

void main() {
  testFitsAllScreens(
    'choose mode',
    (scale) => testApp(const ModePage(), textScale: scale),
  );
}
