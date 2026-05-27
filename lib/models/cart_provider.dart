import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _cartItems = [];
  List<int> _cartQuantities = [];
  
  List<CartItem> get cartItems => _cartItems;
  List<int> get cartQuantities => _cartQuantities;
  int get itemCount => _cartItems.length;
  
  double get totalAmount {
    double total = 0;
    for (int i = 0; i < _cartItems.length; i++) {
      total += _cartItems[i].price * _cartQuantities[i];
    }
    return total;
  }
  
  // Load cart on app start
  Future<void> loadCart() async {
    final data = await CartService.loadCart();
    _cartItems = data['items'];
    _cartQuantities = data['quantities'];
    notifyListeners();
  }
  
  // Add to cart
  Future<void> addToCart(CartItem item, int quantity) async {
    int existingIndex = _cartItems.indexWhere((i) => i.id == item.id);
    
    if (existingIndex >= 0) {
      _cartQuantities[existingIndex] += quantity;
    } else {
      _cartItems.add(item);
      _cartQuantities.add(quantity);
    }
    
    await CartService.saveCart(_cartItems, _cartQuantities);
    notifyListeners();
  }
  
  // Update quantity
  Future<void> updateQuantity(int index, int quantity) async {
    if (quantity <= 0) {
      _cartItems.removeAt(index);
      _cartQuantities.removeAt(index);
    } else {
      _cartQuantities[index] = quantity;
    }
    
    await CartService.saveCart(_cartItems, _cartQuantities);
    notifyListeners();
  }
  
  // Remove item
  Future<void> removeItem(int index) async {
    _cartItems.removeAt(index);
    _cartQuantities.removeAt(index);
    await CartService.saveCart(_cartItems, _cartQuantities);
    notifyListeners();
  }
  
  // Clear cart after order
  Future<void> clearCart() async {
    _cartItems.clear();
    _cartQuantities.clear();
    await CartService.clearCart();
    notifyListeners();
  }
}