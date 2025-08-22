import 'package:flutter/material.dart';
import 'package:iosapp/models/product.dart';

class FavoritesController extends ChangeNotifier {
  final List<Product> _favorites = [];

  List<Product> get favorites => _favorites;
  List<Product> get favoriteItems => List.unmodifiable(_favorites);

  int get favoritesCount => _favorites.length;

  void addToFavorites(Product product) {
    if (!_favorites.contains(product)) {
      _favorites.add(product);
      notifyListeners();
    }
  }

  void removeFromFavorites(Product product) {
    if (_favorites.contains(product)) {
      _favorites.remove(product);
      notifyListeners();
    }
  }

  bool isFavorite(Product product) {
    return _favorites.contains(product);
  }

  void clearFavorites() {
    _favorites.clear();
    notifyListeners();
  }
}
