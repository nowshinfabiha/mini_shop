import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mini_shop/src/routing/app_routes.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/display/app_badge.dart';
import '../providers/cart_providers.dart';

class CartBadgeIcon extends ConsumerWidget {
  const CartBadgeIcon({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartItemCountProvider);

    final iconButton = IconButton(
      icon: const Icon(Icons.shopping_cart_outlined),
      tooltip: 'Cart',
      onPressed: () => context.push(AppRoutes.cart),
    );

    if (count == 0) return iconButton;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Center(
        child: AppBadge(
          label: count > 99 ? '99+' : count.toString(),
          child: iconButton,
        ),
      ),
    );
  }
}
