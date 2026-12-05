import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/shop_item_entity.dart';
import '../../domain/usecases/get_shop_items_usecase.dart';
import '../../../inventory/domain/usecases/get_my_inventory_usecase.dart';
import 'shop_state.dart';

class ShopCubit extends Cubit<ShopState> {
  final GetShopItemsUseCase _getShopItemsUseCase;
  final GetMyInventoryUseCase _getMyInventoryUseCase;
  Set<String> _ownedIds = const {};

  int _currentPage = 1;
  final int _limit = 10;
  bool _isFetching = false;

  ShopCubit(this._getShopItemsUseCase, this._getMyInventoryUseCase)
    : super(ShopInitial());

  /// The shop API does not say what the player owns, so ask the inventory.
  Future<void> refreshOwned() async {
    await _loadOwned();
    final current = state;
    if (current is ShopLoaded) emit(current.copyWith(ownedIds: _ownedIds));
  }

  Future<void> _loadOwned() async {
    try {
      final inventory = await _getMyInventoryUseCase();
      _ownedIds = {for (final item in inventory) item.shopItemId};
    } catch (_) {
      // The shop stays usable; the server still refuses a second purchase.
    }
  }

  Future<void> fetchItems({
    ShopCategory? category,
    ShopRarity? rarity,
    bool refresh = false,
  }) async {
    if (_isFetching) return;
    
    List<ShopItemEntity> currentItems = [];
    ShopCategory? currentCategory = category;
    ShopRarity? currentRarity = rarity;

    if (state is ShopLoaded && !refresh) {
      final currentState = state as ShopLoaded;
      if (currentState.hasReachedMax) return;
      currentItems = currentState.items;
      currentCategory = category ?? currentState.selectedCategory;
      currentRarity = rarity ?? currentState.selectedRarity;
      emit(ShopLoading(isFirstFetch: false));
    } else {
      _currentPage = 1;
      emit(const ShopLoading(isFirstFetch: true));
    }

    _isFetching = true;

    try {
      if (currentItems.isEmpty) await _loadOwned();
      final response = await _getShopItemsUseCase(
        page: _currentPage,
        limit: _limit,
        category: currentCategory,
        rarity: currentRarity,
      );

      _currentPage++;
      final newItems = List<ShopItemEntity>.from(currentItems)..addAll(response.data);
      
      emit(ShopLoaded(
        items: newItems,
        hasReachedMax: response.meta.page >= response.meta.totalPages,
        selectedCategory: currentCategory,
        selectedRarity: currentRarity,
        ownedIds: _ownedIds,
      ));
    } catch (e) {
      if (currentItems.isNotEmpty) {
        emit(ShopLoaded(
          items: currentItems,
          hasReachedMax: false,
          selectedCategory: currentCategory,
          selectedRarity: currentRarity,
          ownedIds: _ownedIds,
        ));
      } else {
        emit(ShopError(e.toString()));
      }
    } finally {
      _isFetching = false;
    }
  }

  void updateFilters({ShopCategory? category, ShopRarity? rarity, bool clearCategory = false, bool clearRarity = false}) {
    if (state is ShopLoaded) {
      final currentState = state as ShopLoaded;
      fetchItems(
        category: clearCategory ? null : (category ?? currentState.selectedCategory),
        rarity: clearRarity ? null : (rarity ?? currentState.selectedRarity),
        refresh: true,
      );
    } else {
      fetchItems(category: category, rarity: rarity, refresh: true);
    }
  }
}
