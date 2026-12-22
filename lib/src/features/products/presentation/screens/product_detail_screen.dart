import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_shop/src/core/error/failure.dart';
import 'package:mini_shop/src/core/i18n/locale_keys.g.dart';
import 'package:mini_shop/src/extensions/context_extension.dart';
import 'package:mini_shop/src/features/cart/presentation/providers/cart_providers.dart';
import 'package:mini_shop/src/features/cart/presentation/widgets/cart_badge_icon.dart';
import 'package:mini_shop/src/shared/helpers/show_toast.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/actions/app_button.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/display/common_image.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/feedback/app_error_widget.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/navigation/app_page_indicator.dart';
import '../../data/models/product.dart';
import '../providers/products_providers.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  final int productId;
  final Product? initialProduct;

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.products_title.tr()),
        actions: const [CartBadgeIcon()],
      ),
      body: widget.initialProduct != null
          ? _buildContent(context, widget.initialProduct!)
          : detailAsync.when(
              data: (product) => _buildContent(context, product),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) {
                final isNoInternet = error is Failure && error.type == FailureType.noInternet;
                return AppErrorWidget(
                  title: isNoInternet
                      ? LocaleKeys.states_no_internet.tr()
                      : LocaleKeys.states_unknown.tr(),
                  message: error.toString(),
                  icon: isNoInternet ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                  onRetry: () => ref.invalidate(productDetailProvider(widget.productId)),
                );
              },
            ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    final cs = context.colors;
    final tt = context.textTheme;
    final images = product.images.isNotEmpty ? product.images : [product.thumbnail];
    final isOutOfStock = product.stock <= 0;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Swipeable image gallery
                SizedBox(
                  height: 300,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: images.length,
                        itemBuilder: (context, index) {
                          final imageUrl = images[index];
                          final isFirst = index == 0;
                          final imageWidget = CommonImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          );

                          return isFirst
                              ? Hero(
                                  tag: 'product-image-${product.id}',
                                  child: imageWidget,
                                )
                              : imageWidget;
                        },
                      ),
                      if (images.length > 1)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: AppPageIndicator(
                              controller: _pageController,
                              count: images.length,
                              activeColor: Colors.white,
                              inactiveColor: Colors.white54,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        product.title,
                        style: tt.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Brand (if available) & Rating & Category
                      Row(
                        children: [
                          if (product.brand != null && product.brand!.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                product.brand!,
                                style: tt.labelMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${product.rating.toStringAsFixed(1)} / 5.0',
                                style: tt.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Stock status
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isOutOfStock
                                  ? cs.errorContainer
                                  : cs.primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isOutOfStock
                                  ? LocaleKeys.products_out_of_stock.tr()
                                  : LocaleKeys.products_in_stock.tr(namedArgs: {'count': '${product.stock}'}),
                              style: tt.labelSmall?.copyWith(
                                color: isOutOfStock
                                    ? cs.onErrorContainer
                                    : cs.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Price section
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          if (product.hasDiscount) ...[
                            Text(
                              '\$${product.discountedPrice.toStringAsFixed(2)}',
                              style: tt.headlineMedium?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: tt.titleMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${product.discountPercentage.round()}% OFF)',
                              style: tt.labelLarge?.copyWith(
                                color: cs.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ] else
                            Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: tt.headlineMedium?.copyWith(
                                color: cs.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                      const Divider(height: 32),

                      // Description
                      Text(
                        LocaleKeys.products_description.tr(),
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Add to Cart button inside SafeArea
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
                label: isOutOfStock
                    ? LocaleKeys.products_out_of_stock.tr()
                    : LocaleKeys.products_add_to_cart.tr(),
                prefixIcon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
                onPressed: isOutOfStock
                    ? null
                    : () {
                        ref.read(cartProvider.notifier).addItem(product);
                        showGlobalToast(
                          message: LocaleKeys.products_added_to_cart.tr(),
                          status: 'success',
                        );
                      },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
