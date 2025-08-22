import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:iosapp/models/favorite_item.dart';
import 'package:iosapp/models/product.dart';

class FavoritesController extends ChangeNotifier {
  static final FavoritesController _instance = FavoritesController._internal();
  factory FavoritesController() => _instance;
  FavoritesController._internal();

  final List<FavoriteItem> _favoriteItems = [];
  
  List<FavoriteItem> get favoriteItems => _favoriteItems;
  
  int get favoritesCount => _favoriteItems.length;

  // Add product to favorites
  void addToFavorites(Product product) {
    try {
      // Check if product already exists in favorites
      final exists = _favoriteItems.any(
        (item) => item.product.id == product.id,
      );

      if (!exists) {
        final favoriteItem = FavoriteItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          product: product,
          addedAt: DateTime.now(),
        );
        _favoriteItems.add(favoriteItem);
        log('Added ${product.productName} to favorites');
        notifyListeners();
      }
    } catch (error) {
      log('Error adding to favorites: $error');
    }
  }

  // Remove product from favorites
  void removeFromFavorites(String productId) {
    try {
      _favoriteItems.removeWhere((item) => item.product.id == productId);
      log('Removed product from favorites');
      notifyListeners();
    } catch (error) {
      log('Error removing from favorites: $error');
    }
  }

  // Toggle favorite status
  void toggleFavorite(Product product) {
    if (isFavorite(product.id)) {
      removeFromFavorites(product.id);
    } else {
      addToFavorites(product);
    }
  }

  // Check if product is in favorites
  bool isFavorite(String productId) {
    return _favoriteItems.any((item) => item.product.id == productId);
  }

  // Clear all favorites
  void clearFavorites() {
    _favoriteItems.clear();
    notifyListeners();
  }
}