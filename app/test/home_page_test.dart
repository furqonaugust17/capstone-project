import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/presentation/bloc/auth_event.dart';
import 'package:app/features/home/presentation/pages/home_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

void main() {
  testFitsAllScreens(
    'home',
    (scale) => testApp(const HomePage(), textScale: scale),
  );

  testWidgets('logout asks first', (tester) async {
    useScreen(tester, screenSizes[2]);
    final auth = FakeAuthBloc();
    await tester.pumpWidget(testApp(const HomePage(), auth: auth));

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tetap Bermain'));
    await tester.pumpAndSettle();
    expect(auth.events, isEmpty);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya, keluar'));
    await tester.pumpAndSettle();
    expect(auth.events, [const AuthLogoutRequested()]);
  });
}
