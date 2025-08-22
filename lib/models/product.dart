class Product {
  final String id;
  final String productName;
  final double productPrice;
  final String category;
  final String subCategory;
  final String description;
  final List<String> images;
  final bool popular;
  final bool recommend;
  final int quantity;

  Product({
    required this.id,
    required this.productName,
    required this.productPrice,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.images,
    required this.popular,
    required this.recommend,
    required this.quantity,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productName': productName,
      'productPrice': productPrice,
      'category': category,
      'subCategory': subCategory,
      'description': description,
      'images': images,
      'popular': popular,
      'recommend': recommend,
      'quantity': quantity,
    };
  }

  // Create from JSON with flexible field mapping
  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle different possible field names from API
    final productName = json['productName'] ??
        json['name'] ??
        json['title'] ??
        'Unknown Product';

    final productPrice = _parsePrice(json['productPrice'] ??
        json['price'] ??
        json['amount'] ??
        0);

    final category = json['category'] ??
        json['categoryName'] ??
        'Uncategorized';

    final subCategory = json['subCategory'] ??
        json['subcategory'] ??
        json['subCategoryName'] ??
        '';

    final description = json['description'] ??
        json['desc'] ??
        json['details'] ??
        'No description available';

    final images = _parseImages(json['images'] ??
        json['image'] ??
        json['photos'] ??
        json['imageUrl'] ??
        []);

    final popular = json['popular'] ??
        json['isPopular'] ??
        json['trending'] ??
        false;

    final recommend = json['recommend'] ??
        json['recommended'] ??
        json['isRecommended'] ??
        false;

    final quantity = json['quantity'] ??
        json['stock'] ??
        json['availableQuantity'] ??
        0;

    return Product(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      productName: productName,
      productPrice: productPrice,
      category: category,
      subCategory: subCategory,
      description: description,
      images: images,
      popular: popular,
      recommend: recommend,
      quantity: quantity is int
          ? quantity
          : int.tryParse(quantity.toString()) ?? 0,
    );
  }

  // Helper method to parse price
  static double _parsePrice(dynamic price) {
    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) {
      // Remove currency symbols and parse
      final cleanPrice = price.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(cleanPrice) ?? 0.0;
    }
    return 0.0;
  }

  // Helper method to parse images
  static List<String> _parseImages(dynamic images) {
    if (images is List) {
      return images.map((img) => img.toString()).toList();
    } else if (images is String) {
      return [images];
    }
    return [];
  }

  // Create a copy with updated values
  Product copyWith({
    String? id,
    String? productName,
    double? productPrice,
    String? category,
    String? subCategory,
    String? description,
    List<String>? images,
    bool? popular,
    bool? recommend,
    int? quantity,
  }) {
    return Product(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      productPrice: productPrice ?? this.productPrice,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      description: description ?? this.description,
      images: images ?? this.images,
      popular: popular ?? this.popular,
      recommend: recommend ?? this.recommend,
      quantity: quantity ?? this.quantity,
    );
  }
}
