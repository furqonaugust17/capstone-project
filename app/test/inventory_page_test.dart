import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/inventory/domain/entities/user_inventory_entity.dart';
import 'package:app/features/inventory/presentation/bloc/inventory_cubit.dart';
import 'package:app/features/inventory/presentation/bloc/inventory_state.dart';
import 'package:app/features/inventory/presentation/pages/inventory_page.dart';
import 'package:app/features/purchase/domain/entities/purchase_history_entity.dart';
import 'package:app/injection/injection.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeInventoryCubit extends Cubit<InventoryState>
    implements InventoryCubit {
  _FakeInventoryCubit() : super(InventoryLoaded([_item]));

  final equipped = <String>[];

  @override
  Future<void> fetchInventory() async => emit(InventoryLoaded([_item]));

  @override
  Future<void> fetchPurchaseHistory() async => emit(
    PurchaseHistoryLoaded([
      PurchaseHistoryEntity(
        id: '1',
        userId: '1',
        shopItemId: '1',
        priceAtPurchase: 1000,
        purchasedAt: DateTime(2026, 6, 28, 10),
      ),
    ]),
  );

  @override
  Future<void> equipItem(String itemId, String category) async =>
      equipped.add('$itemId/$category');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _item = UserInventoryEntity(
  id: '1',
  shopItemId: 'item-1',
  itemName: 'Bingkai Naga Emas yang Sangat Panjang',
  category: 'FRAME',
  rarity: 'LEGENDARY',
  acquiredAt: DateTime(2026),
);

void main() {
  late _FakeInventoryCubit cubit;

  setUp(() async {
    await di.reset();
    di.registerFactory<InventoryCubit>(() => cubit = _FakeInventoryCubit());
  });

  testFitsAllScreens(
    'inventory',
    (scale) => testApp(const InventoryPage(), textScale: scale),
  );

  testWidgets('equips an item and switches to purchase history', (
    tester,
  ) async {
    useScreen(tester, screenSizes[2]);
    await tester.pumpWidget(testApp(const InventoryPage()));

    await tester.tap(find.text('Gunakan'));
    expect(cubit.equipped, ['item-1/frame']);

    await tester.tap(find.text('Riwayat Pembelian'));
    await tester.pumpAndSettle();
    expect(find.text('-1000 Poin'), findsOneWidget);
  });

  testWidgets('a failed load is reported once, without a dialog', (
    tester,
  ) async {
    useScreen(tester, screenSizes[2]);
    await tester.pumpWidget(testApp(const InventoryPage()));
    cubit.emit(const InventoryError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Inventaris belum bisa dibuka'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
  });
}
