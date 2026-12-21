import 'package:mini_shop/src/services/dio_service.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/products_page.dart';

class ProductsRepository {
  ProductsRepository(this._api);

  final DioService _api;

  /// Search wins over category: the API can't combine them.
  Future<ProductsPage> getProducts({
    int limit = 10,
    int skip = 0,
    String query = '',
    String? category,
  }) async {
    final params = <String, dynamic>{'limit': limit, 'skip': skip};
    final String path;
    if (query.trim().isNotEmpty) {
      path = '/products/search';
      params['q'] = query.trim();
    } else if (category != null) {
      path = '/products/category/$category';
    } else {
      path = '/products';
    }
    final json = await _api.get<Map<String, dynamic>>(path, queryParameters: params);
    return ProductsPage.fromJson(json);
  }

  Future<List<ProductCategory>> getCategories() async {
    final json = await _api.get<List<dynamic>>('/products/categories');
    return json.map(ProductCategory.fromJson).toList();
  }

  Future<Product> getProduct(int id) async {
    final json = await _api.get<Map<String, dynamic>>('/products/$id');
    return Product.fromJson(json);
  }
}