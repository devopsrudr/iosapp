import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:iosapp/models/cart_item.dart';
import 'package:iosapp/models/product.dart';

class CartController extends ChangeNotifier {
  static final CartController _instance = CartController._internal();
  factory CartController() => _instance;
  CartController._internal();

  final List<CartItem> _cartItems = [];
  
  List<CartItem> get cartItems => _cartItems;
  
  int get cartCount {
    return _cartItems.fold(0, (total, item) => total + item.quantity);
  }
  
  double get totalAmount {
    return _cartItems.fold(0.0, (total, item) => 
        total + (item.product.productPrice * item.quantity));
  }

  // Add product to cart
  void addToCart(Product product) {
    try {
      final existingIndex = _cartItems.indexWhere(
        (item) => item.product.id == product.id,
      );

      if (existingIndex >= 0) {
        // Update quantity if product already exists
        _cartItems[existingIndex] = CartItem(
          id: _cartItems[existingIndex].id,
          product: product,
          quantity: _cartItems[existingIndex].quantity + 1,
          addedAt: _cartItems[existingIndex].addedAt,
        );
      } else {
        // Add new item
        final cartItem = CartItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          product: product,
          quantity: 1,
          addedAt: DateTime.now(),
        );
        _cartItems.add(cartItem);
      }
      
      log('Added ${product.productName} to cart. Total items: $cartCount');
      notifyListeners();
    } catch (error) {
      log('Error adding to cart: $error');
    }
  }

  // Remove product from cart
  void removeFromCart(String productId) {
    try {
      _cartItems.removeWhere((item) => item.product.id == productId);
      log('Removed product from cart. Total items: $cartCount');
      notifyListeners();
    } catch (error) {
      log('Error removing from cart: $error');
    }
  }

  // Update quantity
  void updateQuantity(String productId, int newQuantity) {
    try {
      if (newQuantity <= 0) {
        removeFromCart(productId);
        return;
      }

      final index = _cartItems.indexWhere(
        (item) => item.product.id == productId,
      );

      if (index >= 0) {
        _cartItems[index] = CartItem(
          id: _cartItems[index].id,
          product: _cartItems[index].product,
          quantity: newQuantity,
          addedAt: _cartItems[index].addedAt,
        );
        log('Updated quantity for ${_cartItems[index].product.productName}: $newQuantity');
        notifyListeners();
      }
    } catch (error) {
      log('Error updating quantity: $error');
    }
  }

  // Check if product is in cart
  bool isInCart(String productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  // Get quantity of product in cart
  int getQuantityInCart(String productId) {
    try {
      final cartItem = _cartItems.firstWhere(
        (item) => item.product.id == productId,
      );
      return cartItem.quantity;
    } catch (e) {
      return 0; // Return 0 if not found
    }
  }

  // Clear cart
  void clearCart() {
    _cartItems.clear();
    log('Cart cleared');
    notifyListeners();
  }
}