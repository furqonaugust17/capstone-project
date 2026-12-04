import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/theme/app_theme.dart';
import 'package:app/shared/widgets/confirm_dialog.dart';

import 'support/screen.dart';

void main() {
  testWidgets('confirm dialog fits and only confirms on the second button', (
    tester,
  ) async {
    useScreen(tester, screenSizes.first);
    final results = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await showConfirmDialog(
                context,
                title: 'Hapus gambarmu?',
                message: 'Gambar yang dihapus tidak bisa kembali.',
                cancelLabel: 'Jangan Hapus',
                confirmLabel: 'Ya, hapus',
              ),
            ),
            child: const Text('buka'),
          ),
        ),
      ),
    );

    for (final choice in ['Jangan Hapus', 'Ya, hapus']) {
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
    }
    expect(results, [false, true]);
  });
}
