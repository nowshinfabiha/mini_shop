import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/src/config/app_config.dart';
import 'package:mini_shop/src/features/cart/data/models/cart_item.dart';
import 'package:mini_shop/src/features/cart/domain/cart_total_calculator.dart';

void main() {
  group('CartTotalCalculator Tests', () {
    const item1 = CartItem(
      id: 1,
      title: 'Item 1',
      thumbnail: 'thumb1.png',
      price: 100.0,
      discountPercentage: 10.0, // discounted price: $90
      quantity: 2, // line total: $180
    );

    const item2 = CartItem(
      id: 2,
      title: 'Item 2',
      thumbnail: 'thumb2.png',
      price: 50.0,
      discountPercentage: 0.0, // discounted price: $50
      quantity: 1, // line total: $50
    );

    test('calculateSubtotal sums line totals correctly', () {
      final subtotal = CartTotalCalculator.calculateSubtotal([item1, item2]);
      expect(subtotal, 230.0);
    });

    test('calculateTotalItemCount sums quantities correctly', () {
      final count = CartTotalCalculator.calculateTotalItemCount([item1, item2]);
      expect(count, 3);
    });

    test('calculateSummary computes correct subtotal, delivery, and total', () {
      final summary = CartTotalCalculator.calculateSummary([item1, item2]);

      expect(summary.subtotal, 230.0);
      expect(summary.deliveryCharge, AppConfig.deliveryCharge);
      expect(summary.total, 230.0 + AppConfig.deliveryCharge);
      expect(summary.totalItemsCount, 3);
    });

    test('calculateSummary returns zero for empty items list', () {
      final summary = CartTotalCalculator.calculateSummary([]);

      expect(summary.subtotal, 0.0);
      expect(summary.deliveryCharge, 0.0);
      expect(summary.total, 0.0);
      expect(summary.totalItemsCount, 0);
    });
  });
}
