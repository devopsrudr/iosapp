import 'package:iosapp/models/product.dart';

class FavoriteItem {
  final String id;
  final Product product;
  final DateTime addedAt;

  FavoriteItem({
    required this.id,
    required this.product,
    required this.addedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.toJson(),
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      id: json['id'],
      product: Product.fromJson(json['product']),
      addedAt: DateTime.parse(json['addedAt']),
    );
  }
}
