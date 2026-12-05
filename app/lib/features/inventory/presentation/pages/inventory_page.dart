import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/inventory/presentation/widgets/inventory_item_card.dart';
import 'package:app/features/inventory/presentation/widgets/purchase_history_tile.dart';
import 'package:app/features/inventory/presentation/widgets/shop_shortcut_card.dart';
import 'package:app/shared/widgets/app_message.dart';
import 'package:app/shared/widgets/custom_app_bar.dart';
import 'package:app/shared/widgets/filter_tabs.dart';
import 'package:app/features/inventory/presentation/bloc/inventory_cubit.dart';
import 'package:app/features/inventory/presentation/bloc/inventory_state.dart';
import 'package:app/injection/injection.dart';
import 'package:app/features/inventory/domain/entities/user_inventory_entity.dart';
import 'package:app/features/purchase/domain/entities/purchase_history_entity.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:app/features/auth/presentation/bloc/auth_state.dart';
import 'package:app/features/auth/presentation/bloc/auth_event.dart';
import 'package:app/shared/widgets/app_loading.dart';
import 'package:app/core/utils/formatters.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di<InventoryCubit>()..fetchInventory(),
      child: const InventoryView(),
    );
  }
}

class InventoryView extends StatefulWidget {
  const InventoryView({super.key});

  @override
  State<InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<InventoryView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
  }

  void _handleTabSelection() {
    setState(() {});
    if (_tabController.indexIsChanging) {
      if (_tabController.index == 0) {
        context.read<InventoryCubit>().fetchInventory();
      } else {
        context.read<InventoryCubit>().fetchPurchaseHistory();
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Inventaris'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppDimensions.screenPaddingX + MediaQuery.paddingOf(context).left,
              AppSpacing.xs,
              AppDimensions.screenPaddingX,
              0,
            ),
            child: FilterTabs<int>(
              minWidth: 180,
              options: const [(0, 'Item Saya'), (1, 'Riwayat Pembelian')],
              selected: _tabController.index,
              onSelected: (index) => _tabController.animateTo(index),
            ),
          ),
          Expanded(
            child: BlocListener<InventoryCubit, InventoryState>(
              listener: (context, state) {
                if (state is EquipSuccess) {
                  _showPopup(context, 'Sukses', 'Item berhasil digunakan!');
                  context.read<AuthBloc>().add(AuthCheckRequested());
                } else if (state is UnequipSuccess) {
                  _showPopup(context, 'Sukses', 'Item berhasil dilepas!');
                  context.read<AuthBloc>().add(AuthCheckRequested());
                } else if (state is InventoryError) {
                  _showPopup(
                    context,
                    'Gagal',
                    'Periksa internetmu, lalu coba lagi.',
                    isError: true,
                  );
                }
              },
              child: BlocBuilder<InventoryCubit, InventoryState>(
                builder: (context, state) {
                  if (state is InventoryLoading) {
                    return const AppLoading(
                      label: 'Memuat inventaris...',
                      cards: 3,
                      cardHeight: 250,
                    );
                  } else if (state is InventoryError) {
                    return AppMessage.failed(
                      title: 'Inventaris belum bisa dibuka',
                      onRetry: () {
                        if (_tabController.index == 0) {
                          context.read<InventoryCubit>().fetchInventory();
                        } else {
                          context.read<InventoryCubit>().fetchPurchaseHistory();
                        }
                      },
                    );
                  } else if (state is InventoryLoaded &&
                      _tabController.index == 0) {
                    final items = state.items;
                    if (items.isEmpty) {
                      return _buildEmptyState();
                    }
                    return _buildInventoryGrid(items);
                  } else if (state is PurchaseHistoryLoaded &&
                      _tabController.index == 1) {
                    final history = state.history;
                    if (history.isEmpty) {
                      return _buildEmptyState();
                    }
                    return _buildHistoryList(history);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPopup(
    BuildContext context,
    String title,
    String message, {
    bool isError = false,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            title,
            style: AppTextStyles.headingLarge.copyWith(
              color: isError ? AppColors.error : AppColors.primary,
            ),
          ),
          content: Text(message, style: AppTextStyles.bodyLarge),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() => AppMessage(
    title: 'Belum ada item',
    message: 'Item yang kamu beli akan tersimpan di sini.',
    icon: Icons.inventory_2_rounded,
    actionLabel: 'Buka Toko',
    onAction: _openShop,
  );

  Future<void> _openShop() async {
    final inventory = context.read<InventoryCubit>();
    await context.push('/shop');
    if (mounted) inventory.fetchInventory();
  }

  Widget _buildInventoryGrid(List<UserInventoryEntity> items) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user = authState is Authenticated ? authState.user : null;

        return RefreshIndicator(
          onRefresh: () async {
            context.read<InventoryCubit>().fetchInventory();
          },
          child: LayoutBuilder(
            builder: (context, constraints) => GridView.builder(
              padding: _listPadding(context),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                mainAxisExtent: (constraints.maxHeight - 32).clamp(
                  220.0,
                  260.0,
                ),
                mainAxisSpacing: AppSpacing.lg,
                crossAxisSpacing: AppSpacing.lg,
              ),
              // The extra cell links to the shop.
              itemCount: items.length + 1,
              itemBuilder: (context, index) {
                if (index == items.length) {
                  return ShopShortcutCard(onTap: _openShop);
                }
                final item = items[index];
                bool isEquipped = false;

                if (user != null && item.itemImageUrl != null) {
                  if (item.category.toLowerCase() == 'avatar') {
                    isEquipped = user.equippedAvatarUrl == item.itemImageUrl;
                  } else if (item.category.toLowerCase() == 'frame') {
                    isEquipped = user.equippedFrameUrl == item.itemImageUrl;
                  } else if (item.category.toLowerCase() == 'theme') {
                    isEquipped = user.equippedThemeUrl == item.itemImageUrl;
                  }
                }

                return InventoryItemCard(
                  item: item,
                  isEquipped: isEquipped,
                  onPressed: () {
                    if (isEquipped) {
                      context.read<InventoryCubit>().unequipItem(
                        item.category.toLowerCase(),
                      );
                    } else {
                      context.read<InventoryCubit>().equipItem(
                        item.shopItemId,
                        item.category.toLowerCase(),
                      );
                    }
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  EdgeInsets _listPadding(BuildContext context) => EdgeInsets.fromLTRB(
    AppDimensions.screenPaddingX + MediaQuery.paddingOf(context).left,
    AppSpacing.md,
    AppDimensions.screenPaddingX + MediaQuery.paddingOf(context).right,
    AppDimensions.screenPaddingBottom + MediaQuery.paddingOf(context).bottom,
  );

  Widget _buildHistoryList(List<PurchaseHistoryEntity> history) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<InventoryCubit>().fetchPurchaseHistory();
      },
      child: ListView.separated(
        padding: _listPadding(context),
        itemCount: history.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.lg),
        itemBuilder: (context, index) {
          final purchase = history[index];
          return PurchaseHistoryTile(
            name: purchase.shopItem?.name ?? 'Item tidak diketahui',
            imageUrl: purchase.shopItem?.imageUrl,
            date: formatDate(purchase.purchasedAt, withTime: true),
            price: purchase.priceAtPurchase,
          );
        },
      ),
    );
  }
}
