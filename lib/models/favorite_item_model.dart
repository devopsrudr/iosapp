import 'package:iosapp/models/product.dart';

class FavoriteItem {
  final Product product;
  final DateTime addedDate;

  FavoriteItem({
    required this.product,
    required this.addedDate,
  });
  
  // Convenience getters to access product properties
  String get id => product.id;
  String get productName => product.productName;
  double get productPrice => product.productPrice;
  String get description => product.description;
  List<String> get images => product.images;
}
