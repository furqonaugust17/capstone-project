import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/core/theme/app_text_styles.dart';
import 'package:app/features/shop/presentation/widgets/rarity_badge.dart';
import 'package:app/shared/widgets/app_button.dart';
import 'package:app/shared/widgets/app_card.dart';
import 'package:app/shared/widgets/custom_app_bar.dart';
import 'package:app/shared/widgets/item_image.dart';
import 'package:app/shared/widgets/price_label.dart';
import 'package:app/features/shop/domain/entities/shop_item_entity.dart';
import 'package:app/features/purchase/presentation/bloc/purchase_cubit.dart';
import 'package:app/features/purchase/presentation/bloc/purchase_state.dart';
import 'package:app/injection/injection.dart';
import 'package:go_router/go_router.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart' as app_auth;
import 'package:app/features/auth/presentation/bloc/auth_event.dart'
    as app_auth;

import 'package:app/features/inventory/presentation/bloc/inventory_cubit.dart';
import 'package:app/features/inventory/presentation/bloc/inventory_state.dart';

class ShopItemDetailPage extends StatelessWidget {
  final ShopItemEntity item;

  const ShopItemDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => di<PurchaseCubit>()),
        BlocProvider(
          create: (context) => di<InventoryCubit>()..fetchInventory(),
        ),
      ],
      child: _ShopItemDetailView(item: item),
    );
  }
}

class _ShopItemDetailView extends StatelessWidget {
  final ShopItemEntity item;

  const _ShopItemDetailView({required this.item});

  void _showPurchaseDialog(
    BuildContext context,
    String message, {
    bool isSuccess = false,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isSuccess ? 'Berhasil' : 'Gagal',
          style: AppTextStyles.headingMedium,
        ),
        content: Text(message, style: AppTextStyles.bodyLarge),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (isSuccess) {
                context.pop(); // Go back to shop
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Detail Item'),
      body: BlocListener<PurchaseCubit, PurchaseState>(
        listener: (context, state) {
          if (state is PurchaseSuccess) {
            context.read<app_auth.AuthBloc>().add(
              app_auth.AuthPointsDeducted(item.price),
            );
            _showPurchaseDialog(
              context,
              'Berhasil membeli ${item.name}!',
              isSuccess: true,
            );
          } else if (state is PurchaseError) {
            _showPurchaseDialog(context, state.message);
          }
        },
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.screenPaddingX,
              AppSpacing.md,
              AppDimensions.screenPaddingX,
              AppDimensions.screenPaddingBottom,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xxl,
              children: [
                Expanded(
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: ItemImage(url: item.imageUrl),
                  ),
                ),
                Expanded(child: _buildInfo(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Text(item.name, style: AppTextStyles.headingLarge),
                RarityBadge(rarity: item.rarity),
                Text(
                  item.description ?? 'Tidak ada deskripsi',
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        PriceLabel(price: item.price),
        BlocBuilder<InventoryCubit, InventoryState>(
          builder: (context, inventoryState) {
            bool isOwned = false;
            if (inventoryState is InventoryLoaded) {
              isOwned = inventoryState.items.any(
                (invItem) => invItem.shopItemId == item.id,
              );
            }

            return BlocBuilder<PurchaseCubit, PurchaseState>(
              builder: (context, purchaseState) {
                final isProcessing = purchaseState is PurchaseLoading;
                // Owned as soon as the purchase succeeds, before any refetch.
                if (purchaseState is PurchaseSuccess) isOwned = true;
                return AppButton(
                  label: isOwned ? 'Telah Dimiliki' : 'Beli Sekarang',
                  isLoading: isProcessing,
                  expand: true,
                  onPressed: isOwned
                      ? null
                      : () => context.read<PurchaseCubit>().buyItem(item.id),
                );
              },
            );
          },
        ),
        const SizedBox(height: AppSpacing.xs),
      ],
    );
  }
}
