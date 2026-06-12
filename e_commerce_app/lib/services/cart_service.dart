import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Save cart to Firestore (for persistence across devices)
  Future<void> saveCart(String userId, List<CartItem> items) async {
    final cartData = items
        .map((item) => {
              'productId': item.product.id,
              'productName': item.product.name,
              'productImage': item.product.imageUrl,
              'price': item.product.price,
              'quantity': item.quantity,
            })
        .toList();

    await _firestore.collection('carts').doc(userId).set({
      'items': cartData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Load cart from Firestore
  Future<List<Map<String, dynamic>>> loadCart(String userId) async {
    final doc = await _firestore.collection('carts').doc(userId).get();
    if (!doc.exists) return [];

    final data = doc.data();
    if (data == null) return [];

    return List<Map<String, dynamic>>.from(data['items'] ?? []);
  }

  // Add single item to Firestore cart
  Future<void> addItemToCart(String userId, Product product, int quantity) async {
    final cartRef = _firestore.collection('carts').doc(userId);
    final doc = await cartRef.get();

    if (!doc.exists) {
      // Create new cart
      await cartRef.set({
        'items': [
          {
            'productId': product.id,
            'productName': product.name,
            'productImage': product.imageUrl,
            'price': product.price,
            'quantity': quantity,
          }
        ],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      // Update existing cart
      final items =
          List<Map<String, dynamic>>.from(doc.data()?['items'] ?? []);

      final existingIndex =
          items.indexWhere((item) => item['productId'] == product.id);

      if (existingIndex >= 0) {
        // Increment quantity if product already in cart
        items[existingIndex]['quantity'] =
            (items[existingIndex]['quantity'] ?? 1) + quantity;
      } else {
        // Add new product
        items.add({
          'productId': product.id,
          'productName': product.name,
          'productImage': product.imageUrl,
          'price': product.price,
          'quantity': quantity,
        });
      }

      await cartRef.update({
        'items': items,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Remove item from Firestore cart
  Future<void> removeItemFromCart(String userId, String productId) async {
    final cartRef = _firestore.collection('carts').doc(userId);
    final doc = await cartRef.get();
    if (!doc.exists) return;

    final items =
        List<Map<String, dynamic>>.from(doc.data()?['items'] ?? []);

    items.removeWhere((item) => item['productId'] == productId);

    await cartRef.update({
      'items': items,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Clear entire cart from Firestore (after order placed)
  Future<void> clearCart(String userId) async {
    await _firestore.collection('carts').doc(userId).set({
      'items': [],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Get real-time cart stream
  Stream<List<Map<String, dynamic>>> cartStream(String userId) {
    return _firestore
        .collection('carts')
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return [];
      return List<Map<String, dynamic>>.from(doc.data()?['items'] ?? []);
    });
  }
}