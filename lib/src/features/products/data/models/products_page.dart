import 'product.dart';

class ProductsPage {
  const ProductsPage({
    required this.products,
    required this.total,
    required this.skip,
  });

  final List<Product> products;
  final int total;
  final int skip;

  factory ProductsPage.fromJson(Map<String, dynamic> json) => ProductsPage(
        products: (json['products'] as List<dynamic>)
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: json['total'] as int,
        skip: json['skip'] as int,
      );
}