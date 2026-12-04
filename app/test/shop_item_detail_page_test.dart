import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/inventory/presentation/bloc/inventory_cubit.dart';
import 'package:app/features/inventory/presentation/bloc/inventory_state.dart';
import 'package:app/features/purchase/presentation/bloc/purchase_cubit.dart';
import 'package:app/features/purchase/presentation/bloc/purchase_state.dart';
import 'package:app/features/shop/domain/entities/shop_item_entity.dart';
import 'package:app/features/shop/presentation/pages/shop_item_detail_page.dart';
import 'package:app/injection/injection.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakePurchaseCubit extends Cubit<PurchaseState> implements PurchaseCubit {
  _FakePurchaseCubit() : super(PurchaseInitial());

  final bought = <String>[];

  @override
  Future<void> buyItem(String shopItemId) async => bought.add(shopItemId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeInventoryCubit extends Cubit<InventoryState>
    implements InventoryCubit {
  _FakeInventoryCubit() : super(const InventoryLoaded([]));

  @override
  Future<void> fetchInventory() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakePurchaseCubit purchase;
  final item = ShopItemEntity(
    id: 'item-1',
    name: 'Bingkai Naga Emas yang Sangat Panjang',
    description: 'Deskripsi panjang sekali. ' * 20,
    price: 1000,
    category: ShopCategory.FRAME,
    rarity: ShopRarity.LEGENDARY,
    isActive: true,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  setUp(() async {
    await di.reset();
    di.registerFactory<PurchaseCubit>(() => purchase = _FakePurchaseCubit());
    di.registerFactory<InventoryCubit>(_FakeInventoryCubit.new);
  });

  testFitsAllScreens(
    'item detail',
    (scale) => testApp(ShopItemDetailPage(item: item), textScale: scale),
  );

  testWidgets('buys the item', (tester) async {
    useScreen(tester, screenSizes[2]);
    await tester.pumpWidget(testApp(ShopItemDetailPage(item: item)));
    await tester.tap(find.text('Beli Sekarang'));
    expect(purchase.bought, ['item-1']);
  });
}
