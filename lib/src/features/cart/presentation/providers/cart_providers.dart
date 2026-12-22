import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_shop/src/core/storage/shared_prefs_provider.dart';
import 'package:mini_shop/src/features/products/data/models/product.dart';
import '../../data/models/cart_item.dart';
import '../../data/repositories/cart_repository.dart';
import '../../domain/cart_total_calculator.dart';

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(ref.watch(sharedPreferencesProvider)),
);

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    return ref.watch(cartRepositoryProvider).loadCart();
  }

  void addItem(Product product) {
    final currentList = List<CartItem>.from(state);
    final index = currentList.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      currentList[index] = currentList[index].copyWith(
        quantity: currentList[index].quantity + 1,
      );
    } else {
      currentList.add(CartItem.fromProduct(product));
    }

    state = currentList;
    ref.read(cartRepositoryProvider).saveCart(state);
  }

  void updateQuantity(int productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }

    final currentList = List<CartItem>.from(state);
    final index = currentList.indexWhere((item) => item.id == productId);

    if (index >= 0) {
      currentList[index] = currentList[index].copyWith(quantity: quantity);
      state = currentList;
      ref.read(cartRepositoryProvider).saveCart(state);
    }
  }

  void removeItem(int productId) {
    state = state.where((item) => item.id != productId).toList();
    ref.read(cartRepositoryProvider).saveCart(state);
  }

  void clearCart() {
    state = [];
    ref.read(cartRepositoryProvider).clearCart();
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);

final cartSummaryProvider = Provider<CartSummary>((ref) {
  final items = ref.watch(cartProvider);
  return CartTotalCalculator.calculateSummary(items);
});

final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return CartTotalCalculator.calculateTotalItemCount(items);
});
