import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mini_shop/src/core/i18n/locale_keys.g.dart';
import 'package:mini_shop/src/extensions/context_extension.dart';
import 'package:mini_shop/src/routing/app_routes.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/actions/app_button.dart';
import '../providers/cart_providers.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final summary = ref.watch(cartSummaryProvider);
    final cs = context.colors;
    final tt = context.textTheme;

    final isEmpty = cartItems.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.checkout_title.tr()),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.checkout_order_summary.tr(),
                    style: tt.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Order items list preview
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: cs.outlineVariant),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: cartItems.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return ListTile(
                          title: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('Qty: ${item.quantity} × \$${item.discountedPrice.toStringAsFixed(2)}'),
                          trailing: Text(
                            '\$${item.lineTotal.toStringAsFixed(2)}',
                            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Calculations Card
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: cs.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                LocaleKeys.cart_subtotal.tr(),
                                style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              Text(
                                '\$${summary.subtotal.toStringAsFixed(2)}',
                                style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                LocaleKeys.cart_delivery.tr(),
                                style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              Text(
                                '\$${summary.deliveryCharge.toStringAsFixed(2)}',
                                style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                LocaleKeys.cart_total.tr(),
                                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '\$${summary.total.toStringAsFixed(2)}',
                                style: tt.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Place Order Button inside SafeArea
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                boxShadow: [
                  BoxShadow(
                    color: cs.shadow.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: LocaleKeys.checkout_place_order.tr(),
                  prefixIcon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                  onPressed: isEmpty
                      ? null
                      : () {
                          ref.read(cartProvider.notifier).clearCart();
                          context.go(AppRoutes.orderSuccess);
                        },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
