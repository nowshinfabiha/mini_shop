class ProductCategory {
  const ProductCategory({required this.slug, required this.name});

  final String slug;
  final String name;

  /// Handles both API shapes: a plain string, or {slug, name, url}.
  factory ProductCategory.fromJson(dynamic json) {
    if (json is String) {
      return ProductCategory(slug: json, name: _prettify(json));
    }
    final map = json as Map<String, dynamic>;
    final slug = map['slug'] as String;
    return ProductCategory(
        slug: slug, name: map['name'] as String? ?? _prettify(slug));
  }

  static String _prettify(String slug) => slug
      .split('-')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}