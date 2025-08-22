import 'package:flutter/material.dart';
import 'package:iosapp/models/product.dart';

class CartController extends ChangeNotifier {
  final List<Product> _cartItems = [];

  void addToCart(Product product) {
    _cartItems.add(product);
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _cartItems.remove(product);
    notifyListeners();
  }

  int get cartCount => _cartItems.length;

  double get totalAmount {
    return _cartItems.fold(0, (total, item) => total + item.productPrice);
  }

  List<Product> get cartItems => List.unmodifiable(_cartItems);

  bool isInCart(Product product) {
    return _cartItems.contains(product);
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  int getProductQuantity(String productId) {
    return _cartItems.where((item) => item.id == productId).length;
  }

  void updateQuantity(Product product, int quantity) {
    _cartItems.removeWhere((item) => item.id == product.id);
    for (int i = 0; i < quantity; i++) {
      _cartItems.add(product);
    }
    notifyListeners();
  }
}
