import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mini_shop/src/core/i18n/locale_keys.g.dart';
import 'package:mini_shop/src/extensions/context_extension.dart';
import 'package:mini_shop/src/routing/app_routes.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/actions/app_button.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/feedback/app_empty_state.dart';
import '../providers/cart_providers.dart';
import '../widgets/cart_item_row.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final cartSummary = ref.watch(cartSummaryProvider);
    final cs = context.colors;
    final tt = context.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.cart_title.tr()),
      ),
      body: cartItems.isEmpty
          ? AppEmptyState(
              icon: Icons.shopping_cart_outlined,
              title: LocaleKeys.cart_empty_title.tr(),
              subtitle: LocaleKeys.cart_empty_subtitle.tr(),
              actionLabel: LocaleKeys.cart_continue_shopping.tr(),
              onAction: () => context.go(AppRoutes.home),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      return CartItemRow(item: cartItems[index]);
                    },
                  ),
                ),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              LocaleKeys.cart_subtotal.tr(),
                              style: tt.bodyLarge?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '\$${cartSummary.subtotal.toStringAsFixed(2)}',
                              style: tt.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: AppButton(
                            label: LocaleKeys.cart_checkout.tr(),
                            prefixIcon: const Icon(Icons.arrow_forward_rounded, size: 20),
                            onPressed: () {
                              context.push(AppRoutes.checkout);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
