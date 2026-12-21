class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.images,
    this.brand,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price; // original price in USD
  final double discountPercentage;
  final double rating;
  final int stock;
  final String? brand; // some DummyJSON products have no brand
  final String thumbnail;
  final List<String> images;

  double get discountedPrice => price * (1 - discountPercentage / 100);
  bool get hasDiscount => discountPercentage > 0;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as int,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? '',
        price: (json['price'] as num).toDouble(),
        discountPercentage:
            (json['discountPercentage'] as num?)?.toDouble() ?? 0,
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        stock: json['stock'] as int? ?? 0,
        brand: json['brand'] as String?,
        thumbnail: json['thumbnail'] as String? ?? '',
        images: (json['images'] as List<dynamic>? ?? const []).cast<String>(),
      );
}