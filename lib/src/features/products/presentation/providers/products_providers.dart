import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_shop/src/core/error/failure.dart';
import 'package:mini_shop/src/services/dio_service.dart';
import '../../data/models/product.dart';
import '../../data/models/product_category.dart';
import '../../data/repositories/products_repository.dart';

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => ProductsRepository(ref.watch(dioServiceProvider)),
);

final categoriesProvider = FutureProvider<List<ProductCategory>>(
  (ref) => ref.watch(productsRepositoryProvider).getCategories(),
);

final productDetailProvider =
    FutureProvider.autoDispose.family<Product, int>(
  (ref, id) => ref.watch(productsRepositoryProvider).getProduct(id),
);

/// null = the "All" chip.
class SelectedCategoryNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? slug) {
    state = slug;
    if (slug != null) ref.read(searchQueryProvider.notifier).clear();
  }
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String?>(
        SelectedCategoryNotifier.new);

/// Already-debounced query (the search bar widget applies the 400 ms debounce).
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String q) {
    state = q;
    if (q.trim().isNotEmpty) {
      ref.read(selectedCategoryProvider.notifier).select(null);
    }
  }

  void clear() => state = '';
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class ProductListState {
  const ProductListState({
    this.products = const [],
    this.total = 0,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Product> products;
  final int total;
  final bool isLoadingMore;
  final Failure? loadMoreError;

  bool get hasMore => products.length < total;

  ProductListState copyWith({
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearLoadMoreError = false,
  }) =>
      ProductListState(
        products: products,
        total: total,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
      );
}

class ProductListNotifier extends AsyncNotifier<ProductListState> {
  static const _pageSize = 10;

  // Re-runs automatically when the search text or category changes.
  @override
  Future<ProductListState> build() async {
    final query = ref.watch(searchQueryProvider);
    final category = ref.watch(selectedCategoryProvider);
    final page = await ref.read(productsRepositoryProvider).getProducts(
          limit: _pageSize,
          query: query,
          category: category,
        );
    return ProductListState(products: page.products, total: page.total);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    final query = ref.read(searchQueryProvider);
    final category = ref.read(selectedCategoryProvider);

    state = AsyncData(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));
    try {
      final page = await ref.read(productsRepositoryProvider).getProducts(
            limit: _pageSize,
            skip: current.products.length,
            query: query,
            category: category,
          );
      // Drop stale results if the filter changed while this was in flight.
      if (query != ref.read(searchQueryProvider) ||
          category != ref.read(selectedCategoryProvider)) {
        return;
      }
      state = AsyncData(ProductListState(
        products: [...current.products, ...page.products],
        total: page.total,
      ));
    } on Failure catch (e) {
      state = AsyncData(current.copyWith(isLoadingMore: false, loadMoreError: e));
    } catch (e) {
      state = AsyncData(current.copyWith(
        isLoadingMore: false,
        loadMoreError: const Failure(FailureType.unknown, 'Something went wrong'),
      ));
    }
  }
}

final productListProvider =
    AsyncNotifierProvider<ProductListNotifier, ProductListState>(
        ProductListNotifier.new);
