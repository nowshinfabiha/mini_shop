import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:mini_shop/src/features/cart/presentation/screens/cart_screen.dart';
import 'package:mini_shop/src/features/cart/presentation/screens/checkout_screen.dart';
import 'package:mini_shop/src/features/cart/presentation/screens/order_success_screen.dart';
import 'package:mini_shop/src/features/products/data/models/product.dart';
import 'package:mini_shop/src/features/products/presentation/screens/product_detail_screen.dart';
import 'package:mini_shop/src/features/products/presentation/screens/product_list_screen.dart';
import 'package:mini_shop/src/middleware/app_route_observer.dart';
import 'package:mini_shop/src/routing/app_routes.dart';
import 'package:mini_shop/src/routing/global_navigator.dart';
import 'package:mini_shop/src/shared/widgets/ui/ui_showcase_screen.dart';

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.home,
  observers: <NavigatorObserver>[AppRouteObserver()],
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) => const ProductListScreen(),
    ),
    GoRoute(
      path: '${AppRoutes.productDetail}/:id',
      name: 'productDetail',
      builder: (context, state) {
        final idStr = state.pathParameters['id'] ?? '0';
        final id = int.tryParse(idStr) ?? 0;
        final extraProduct = state.extra as Product?;
        return ProductDetailScreen(
          productId: id,
          initialProduct: extraProduct,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.cart,
      name: 'cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkout,
      name: 'checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: AppRoutes.orderSuccess,
      name: 'orderSuccess',
      builder: (context, state) => const OrderSuccessScreen(),
    ),
    if (kDebugMode)
      GoRoute(
        path: AppRoutes.uiShowcase,
        name: 'uiShowcase',
        builder: (context, state) => const UiShowcaseScreen(),
      ),
  ],
);
