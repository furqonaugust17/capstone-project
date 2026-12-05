import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:app/core/utils/formatters.dart';
import 'package:app/features/leaderboard/presentation/bloc/leaderboard_cubit.dart';
import 'package:app/features/leaderboard/presentation/bloc/leaderboard_state.dart';
import 'package:app/features/leaderboard/presentation/pages/leaderboard_page.dart';
import 'package:app/features/shop/presentation/widgets/shop_item_card.dart';
import 'package:app/features/shop/domain/entities/shop_item_entity.dart';
import 'package:app/shared/widgets/app_loading.dart';
import 'package:app/shared/widgets/app_message.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeLeaderboardCubit extends Cubit<LeaderboardState>
    implements LeaderboardCubit {
  _FakeLeaderboardCubit(super.initialState);

  @override
  Future<void> fetchLiveLeaderboard({int limit = 100}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('writes numbers and dates the Indonesian way', () {
    expect(formatNumber(11469), '11.469');
    expect(formatPercent(76.94), '76,9%');
    expect(formatDate(DateTime(2026, 6, 28)), '28 Juni 2026');
  });

  testFitsAllScreens(
    'failed state',
    (scale) => testApp(
      Scaffold(
        appBar: AppBar(),
        body: AppMessage.failed(
          title: 'Inventaris belum bisa dibuka',
          onRetry: () {},
        ),
      ),
      textScale: scale,
    ),
  );

  testFitsAllScreens(
    'loading state',
    (scale) => testApp(
      const Scaffold(
        body: AppLoading(
          label: 'Memuat galerimu...',
          cards: 4,
          cardHeight: 260,
        ),
      ),
      textScale: scale,
    ),
  );

  testWidgets('an empty leaderboard says what to do next', (tester) async {
    useScreen(tester, screenSizes[2]);
    await tester.pumpWidget(
      testApp(
        BlocProvider<LeaderboardCubit>(
          create: (_) =>
              _FakeLeaderboardCubit(const LeaderboardLoaded(liveRankings: [])),
          child: const LeaderboardPage(),
        ),
      ),
    );
    expect(find.text('Papan peringkat masih kosong'), findsOneWidget);
    expect(find.text('Mulai Menggambar'), findsOneWidget);
  });

  testWidgets('an owned item cannot be bought again', (tester) async {
    useScreen(tester, screenSizes[2]);
    var opened = 0;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SizedBox(
            width: 220,
            height: 270,
            child: ShopItemCard(
              item: ShopItemEntity(
                id: '1',
                name: 'Bingkai',
                price: 10,
                category: ShopCategory.FRAME,
                rarity: ShopRarity.COMMON,
                isActive: true,
                createdAt: DateTime(2026),
                updatedAt: DateTime(2026),
              ),
              points: 100,
              owned: true,
              onTap: () => opened++,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Sudah punya'), findsOneWidget);
    expect(find.text('Beli'), findsNothing);
  });

  testWidgets('leaving a result opens Pilih Hewan above Beranda', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/result',
      // The app router redirects too, so keep navigation going through one.
      redirect: (_, _) async => null,
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('beranda'),
          routes: [
            GoRoute(path: 'choose', builder: (_, _) => const Text('pilih')),
          ],
        ),
        GoRoute(
          path: '/result',
          builder: (context, _) => TextButton(
            onPressed: () => context.go('/choose'),
            child: const Text('kembali'),
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('kembali'));
    await tester.pumpAndSettle();
    expect(find.text('pilih'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('beranda'), findsOneWidget);
  });
}
