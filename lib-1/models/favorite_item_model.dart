import 'product_model.dart';

class FavoriteItem extends Product {
  final DateTime addedDate;

  FavoriteItem({
    required String id,
    required String name,
    required String description,
    required double price,
    required String imageUrl,
    required this.addedDate,
  }) : super(id: id, name: name, description: description, price: price, imageUrl: imageUrl);
}