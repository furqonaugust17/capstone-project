import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/presentation/bloc/auth_event.dart';
import 'package:app/features/auth/presentation/bloc/auth_state.dart';
import 'package:app/features/auth/presentation/pages/login_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

void main() {
  testFitsAllScreens(
    'login',
    (scale) => testApp(
      const LoginPage(),
      auth: FakeAuthBloc(const Unauthenticated()),
      textScale: scale,
    ),
  );

  testWidgets('submits only a valid form', (tester) async {
    useScreen(tester, screenSizes[2]);
    final auth = FakeAuthBloc(const Unauthenticated());
    await tester.pumpWidget(testApp(const LoginPage(), auth: auth));

    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Email tidak boleh kosong'), findsOneWidget);
    expect(auth.events, isEmpty);

    final fields = find.byType(EditableText);
    await tester.enterText(fields.first, 'sam@example.com');
    await tester.enterText(fields.last, 'rahasia1');
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    expect(auth.events, [
      const AuthLoginRequested(email: 'sam@example.com', password: 'rahasia1'),
    ]);
  });
}
