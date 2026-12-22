import 'package:mini_shop/src/config/app_config.dart';
import '../data/models/cart_item.dart';

class CartSummary {
  const CartSummary({
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
    required this.totalItemsCount,
  });

  final double subtotal;
  final double deliveryCharge;
  final double total;
  final int totalItemsCount;
}

abstract final class CartTotalCalculator {
  CartTotalCalculator._();

  static double calculateSubtotal(List<CartItem> items) {
    return items.fold(0, (sum, item) => sum + item.lineTotal);
  }

  static int calculateTotalItemCount(List<CartItem> items) {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  static CartSummary calculateSummary(List<CartItem> items) {
    if (items.isEmpty) {
      return const CartSummary(
        subtotal: 0,
        deliveryCharge: 0,
        total: 0,
        totalItemsCount: 0,
      );
    }

    final subtotal = calculateSubtotal(items);
    const delivery = AppConfig.deliveryCharge;
    final total = subtotal + delivery;
    final count = calculateTotalItemCount(items);

    return CartSummary(
      subtotal: subtotal,
      deliveryCharge: delivery,
      total: total,
      totalItemsCount: count,
    );
  }
}
