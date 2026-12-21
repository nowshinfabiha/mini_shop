import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:mini_shop/src/features/products/presentation/screens/product_list_screen.dart';
import 'package:mini_shop/src/middleware/app_route_observer.dart';
import 'package:mini_shop/src/routing/global_navigator.dart';
import 'package:mini_shop/src/routing/app_routes.dart';

import 'package:mini_shop/src/shared/widgets/ui/ui_showcase_screen.dart';
import 'package:flutter/foundation.dart';

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.onboarding,
  observers: <NavigatorObserver>[AppRouteObserver()],
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.onboarding,
      name: 'onboarding',
      builder: (context, state) => const ProductListScreen(),
    ),
    // GoRoute(
    //   path: AppRoutes.login,
    //   name: 'login',
    //   builder: (context, state) => const LoginScreen(),
    // ),
    // GoRoute(
    //   path: AppRoutes.signup,
    //   name: 'signup',
    //   builder: (context, state) => const SignupScreen(),
    // ),
    if (kDebugMode)
      GoRoute(
        path: AppRoutes.uiShowcase,
        name: 'uiShowcase',
        builder: (context, state) => const UiShowcaseScreen(),
      ),
  ],
);
