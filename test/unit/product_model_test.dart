import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/src/features/products/data/models/product.dart';
import 'package:mini_shop/src/features/products/data/models/product_category.dart';

void main() {
  group('Product Model Tests', () {
    test('Product.fromJson parses valid json correctly', () {
      final json = {
        'id': 1,
        'title': 'Test Product',
        'description': 'Description',
        'category': 'beauty',
        'price': 100, // integer num from json
        'discountPercentage': 10.5,
        'rating': 4.5,
        'stock': 20,
        'brand': 'TestBrand',
        'thumbnail': 'https://example.com/thumb.png',
        'images': ['https://example.com/img1.png'],
      };

      final product = Product.fromJson(json);

      expect(product.id, 1);
      expect(product.title, 'Test Product');
      expect(product.price, 100.0);
      expect(product.discountPercentage, 10.5);
      expect(product.discountedPrice, 89.55);
      expect(product.hasDiscount, true);
      expect(product.brand, 'TestBrand');
    });

    test('Product.fromJson handles missing nullable brand and no discount', () {
      final json = {
        'id': 2,
        'title': 'No Brand Product',
        'description': 'Desc',
        'category': 'fragrances',
        'price': 50.0,
        'discountPercentage': 0,
        'rating': 3.0,
        'stock': 0,
        'thumbnail': 'https://example.com/thumb2.png',
        'images': <String>[],
      };

      final product = Product.fromJson(json);

      expect(product.brand, isNull);
      expect(product.hasDiscount, false);
      expect(product.discountedPrice, 50.0);
    });

    test('ProductCategory.fromJson handles both string and map json formats', () {
      final cat1 = ProductCategory.fromJson('beauty-products');
      expect(cat1.slug, 'beauty-products');
      expect(cat1.name, 'Beauty Products');

      final cat2 = ProductCategory.fromJson({
        'slug': 'laptops',
        'name': 'Laptops',
        'url': 'https://dummyjson.com/products/category/laptops',
      });
      expect(cat2.slug, 'laptops');
      expect(cat2.name, 'Laptops');
    });
  });
}
