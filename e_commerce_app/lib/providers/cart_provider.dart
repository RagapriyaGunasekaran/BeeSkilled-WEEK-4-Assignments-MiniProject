import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/cart_item.dart';   
import '../models/product.dart';     

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  final _uuid = const Uuid();

  Map<String, CartItem> get items => {..._items};
  int get itemCount => _items.length;

  // Total quantity of all items
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  // Total price
  double get totalAmount =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  // Check if a product is already in cart
  bool isInCart(String productId) =>
      _items.values.any((item) => item.product.id == productId);

  // Add item or increment quantity
  void addItem(Product product) {
    final existing = _items.values
        .where((item) => item.product.id == product.id)
        .toList();

    if (existing.isNotEmpty) {
      existing.first.quantity++;
    } else {
      final id = _uuid.v4();
      _items[id] = CartItem(id: id, product: product);
    }
    notifyListeners();
  }

  // Remove one quantity or remove entirely
  void removeItem(String cartItemId) {
    if (!_items.containsKey(cartItemId)) return;

    if (_items[cartItemId]!.quantity > 1) {
      _items[cartItemId]!.quantity--;
    } else {
      _items.remove(cartItemId);
    }
    notifyListeners();
  }

  // Delete item from cart entirely
  void deleteItem(String cartItemId) {
    _items.remove(cartItemId);
    notifyListeners();
  }

  // Clear entire cart (after order placed)
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // Convert cart to list of maps for Firestore
  List<Map<String, dynamic>> toOrderItems() {
    return _items.values.map((item) => item.toMap()).toList();
  }
}