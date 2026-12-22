import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_shop/src/config/app_config.dart';
import 'package:mini_shop/src/core/error/failure.dart';
import 'package:mini_shop/src/core/i18n/locale_keys.g.dart';
import 'package:mini_shop/src/extensions/context_extension.dart';
import 'package:mini_shop/src/features/cart/presentation/widgets/cart_badge_icon.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/feedback/app_empty_state.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/feedback/app_error_widget.dart';
import 'package:mini_shop/src/theme/theme_mode_provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../providers/products_providers.dart';
import '../widgets/category_chips_row.dart';
import '../widgets/product_card.dart';
import '../widgets/product_search_bar.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= AppConfig.loadMoreThreshold) {
      ref.read(productListProvider.notifier).loadMore();
    }
  }

  Future<void> _onRefresh() async {
    ref.invalidate(productListProvider);
    ref.invalidate(categoriesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final productsStateAsync = ref.watch(productListProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && context.theme.brightness == Brightness.dark);

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.products_title.tr()),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            tooltip: isDark ? 'Light Mode' : 'Dark Mode',
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme(context.theme.brightness);
            },
          ),
          const CartBadgeIcon(),
        ],
      ),
      body: Column(
        children: [
          const ProductSearchBar(),
          const CategoryChipsRow(),
          const SizedBox(height: 8),
          Expanded(
            child: productsStateAsync.when(
              data: (state) {
                if (state.products.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView(
                      children: [
                        const SizedBox(height: 100),
                        AppEmptyState(
                          icon: Icons.search_off_rounded,
                          title: LocaleKeys.products_no_products.tr(),
                          subtitle: 'Try clearing your search or selecting a different category.',
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final product = state.products[index];
                              return ProductCard(product: product);
                            },
                            childCount: state.products.length,
                          ),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                        ),
                      ),
                      if (state.isLoadingMore)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        ),
                      if (state.loadMoreError != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  state.loadMoreError!.message,
                                  style: TextStyle(color: context.colors.error),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    ref.read(productListProvider.notifier).loadMore();
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: Text(LocaleKeys.states_retry.tr()),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  ),
                );
              },
              loading: () => Skeletonizer(
                enabled: true,
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.62,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: 6,
                  itemBuilder: (_, __) => Card(
                    child: Container(height: 200, color: Colors.grey),
                  ),
                ),
              ),
              error: (error, _) {
                final isNoInternet = error is Failure && error.type == FailureType.noInternet;
                final title = isNoInternet
                    ? LocaleKeys.states_no_internet.tr()
                    : LocaleKeys.states_unknown.tr();
                final icon = isNoInternet ? Icons.wifi_off_rounded : Icons.error_outline_rounded;

                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView(
                    children: [
                      const SizedBox(height: 80),
                      AppErrorWidget(
                        title: title,
                        message: error.toString(),
                        icon: icon,
                        onRetry: _onRefresh,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
