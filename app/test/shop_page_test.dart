import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/shop/domain/entities/shop_item_entity.dart';
import 'package:app/features/shop/presentation/bloc/shop_cubit.dart';
import 'package:app/features/shop/presentation/bloc/shop_state.dart';
import 'package:app/features/shop/presentation/pages/shop_page.dart';
import 'package:app/injection/injection.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeShopCubit extends Cubit<ShopState> implements ShopCubit {
  _FakeShopCubit(super.initialState);

  @override
  Future<void> fetchItems({
    bool refresh = false,
    ShopCategory? category,
    ShopRarity? rarity,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ShopItemEntity _item(int price, ShopRarity rarity) => ShopItemEntity(
  id: '$price',
  name: 'Bingkai Naga Emas yang Sangat Panjang',
  price: price,
  category: ShopCategory.FRAME,
  rarity: rarity,
  isActive: true,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  setUp(() async {
    await di.reset();
    di.registerFactory<ShopCubit>(
      () => _FakeShopCubit(
        ShopLoaded(
          items: [
            _item(150, ShopRarity.COMMON),
            _item(99999999, ShopRarity.LEGENDARY),
          ],
          hasReachedMax: true,
        ),
      ),
    );
  });

  testFitsAllScreens(
    'shop',
    (scale) => testApp(const ShopPage(), textScale: scale),
  );

  testWidgets('offers to buy only what the points cover', (tester) async {
    useScreen(tester, screenSizes[2]);
    await tester.pumpWidget(testApp(const ShopPage()));
    // The fake user has 1234567 points.
    expect(find.text('Beli'), findsOneWidget);
    expect(find.text('Kumpulkan 98765432 lagi'), findsOneWidget);
  });
}
