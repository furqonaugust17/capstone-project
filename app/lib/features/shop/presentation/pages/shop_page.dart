import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/core/theme/app_dimensions.dart';
import 'package:app/core/theme/app_spacing.dart';
import 'package:app/features/shop/presentation/widgets/shop_item_card.dart';
import 'package:app/shared/widgets/app_message.dart';
import 'package:app/shared/widgets/custom_app_bar.dart';
import 'package:app/shared/widgets/filter_tabs.dart';
import 'package:app/shared/widgets/points_pill.dart';
import 'package:app/features/shop/presentation/bloc/shop_cubit.dart';
import 'package:app/features/shop/presentation/bloc/shop_state.dart';
import 'package:app/features/shop/domain/entities/shop_item_entity.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:app/features/auth/presentation/bloc/auth_state.dart';
import 'package:app/injection/injection.dart';
import 'package:go_router/go_router.dart';
import 'package:app/shared/widgets/app_loading.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di<ShopCubit>()..fetchItems(),
      child: const ShopView(),
    );
  }
}

class ShopView extends StatefulWidget {
  const ShopView({super.key});

  @override
  State<ShopView> createState() => _ShopViewState();
}

class _ShopViewState extends State<ShopView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ShopCubit>().fetchItems();
    }
  }

  Widget _buildCategoryTabs(ShopCategory? selectedCategory) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.screenPaddingX,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FilterTabs<ShopCategory?>(
          options: const [
            (null, 'Semua'),
            (ShopCategory.AVATAR, 'Avatar'),
            (ShopCategory.FRAME, 'Bingkai'),
            (ShopCategory.STICKER, 'Stiker'),
            (ShopCategory.THEME, 'Tema'),
          ],
          selected: selectedCategory,
          onSelected: (cat) => context.read<ShopCubit>().updateFilters(
            category: cat,
            clearCategory: cat == null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final points = authState is Authenticated ? authState.user.totalPoint : 0;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Toko Item',
        actions: [PointsPill(label: '$points Poin')],
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<ShopCubit, ShopState>(
          builder: (context, state) {
            return Column(
              children: [
                const SizedBox(height: AppSpacing.xs),
                _buildCategoryTabs(
                  state is ShopLoaded ? state.selectedCategory : null,
                ),
                Expanded(child: _buildContent(context, state, points)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ShopState state, int points) {
    if (state is ShopLoading && state.isFirstFetch) {
      return const AppLoading(
        label: 'Memuat toko...',
        cards: 4,
        cardHeight: 220,
      );
    }
    if (state is ShopError) {
      return AppMessage.failed(
        title: 'Toko belum bisa dibuka',
        onRetry: () => context.read<ShopCubit>().fetchItems(refresh: true),
      );
    }
    final items = state is ShopLoaded ? state.items : <ShopItemEntity>[];
    if (items.isEmpty) {
      final filtered = state is ShopLoaded && state.selectedCategory != null;
      return AppMessage(
        title: filtered ? 'Belum ada barang di sini' : 'Toko masih kosong',
        message: filtered
            ? 'Lihat jenis barang lainnya dulu, ya.'
            : 'Barang baru akan muncul di sini.',
        icon: Icons.storefront_rounded,
      );
    }
    final owned = state is ShopLoaded ? state.ownedIds : const <String>{};

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ShopCubit>().fetchItems(refresh: true);
      },
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.screenPaddingX,
            AppSpacing.sm,
            AppDimensions.screenPaddingX,
            AppDimensions.screenPaddingBottom,
          ),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 230,
            mainAxisExtent: (constraints.maxHeight - 28).clamp(232.0, 270.0),
            mainAxisSpacing: AppSpacing.lg,
            crossAxisSpacing: AppSpacing.lg,
          ),
          itemCount: state is ShopLoaded && !state.hasReachedMax
              ? items.length + 2
              : items.length,
          itemBuilder: (context, index) {
            if (index >= items.length) {
              return const Center(child: CircularProgressIndicator());
            }
            final item = items[index];
            return ShopItemCard(
              item: item,
              points: points,
              owned: owned.contains(item.id),
              onTap: () async {
                final shop = context.read<ShopCubit>();
                await context.push('/shop/${item.id}', extra: item);
                if (!shop.isClosed) await shop.refreshOwned();
              },
            );
          },
        ),
      ),
    );
  }
}
