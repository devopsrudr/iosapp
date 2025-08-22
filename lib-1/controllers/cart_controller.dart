import 'package:flutter/foundation.dart';
import '../models/product_model.dart';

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
    return _cartItems.fold(0, (total, item) => total + item.price);
  }

  List<Product> get cartItems => List.unmodifiable(_cartItems);

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  int getProductQuantity(Product product) {
    return _cartItems.where((item) => item.id == product.id).length;
  }

  void updateQuantity(Product product, int quantity) {
    _cartItems.removeWhere((item) => item.id == product.id);
    for (int i = 0; i < quantity; i++) {
      _cartItems.add(product);
    }
    notifyListeners();
  }
}