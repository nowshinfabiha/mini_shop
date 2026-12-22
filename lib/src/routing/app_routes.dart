/// Centralized route path constants for GoRouter.
abstract final class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String productDetail = '/products';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderSuccess = '/order-success';

  /// Debug-only component gallery.
  static const String uiShowcase = '/debug/ui-showcase';
}
