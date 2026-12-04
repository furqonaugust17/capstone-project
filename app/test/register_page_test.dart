import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/presentation/bloc/auth_state.dart';
import 'package:app/features/auth/presentation/pages/register_page.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

void main() {
  testFitsAllScreens(
    'register',
    (scale) => testApp(
      const RegisterPage(),
      auth: FakeAuthBloc(const Unauthenticated()),
      textScale: scale,
    ),
  );

  testWidgets('keeps the old validation rules', (tester) async {
    useScreen(tester, screenSizes[2]);
    final auth = FakeAuthBloc(const Unauthenticated());
    await tester.pumpWidget(testApp(const RegisterPage(), auth: auth));

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();
    expect(find.text('Minimal 3 karakter'), findsOneWidget);
    expect(find.text('Format email tidak valid'), findsOneWidget);
    expect(find.text('Minimal 6 karakter'), findsOneWidget);
    expect(auth.events, isEmpty);
  });
}
