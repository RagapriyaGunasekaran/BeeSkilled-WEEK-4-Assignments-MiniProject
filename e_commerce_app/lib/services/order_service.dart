import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as app_order;
import '../models/cart_item.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Place a new order
  Future<String> placeOrder({
  required String userId,
  required List<CartItem> cartItems,
  required double totalAmount,
  required String shippingAddress,
  String paymentMethod = 'Mock Payment',
}) async {
  final orderData = {
    'userId': userId,
    'items': cartItems.map((item) => item.toMap()).toList(),
    'totalAmount': totalAmount,
    'status': app_order.OrderStatus.pending.name,   // ← prefix
    'createdAt': FieldValue.serverTimestamp(),
    'shippingAddress': shippingAddress,
    'paymentMethod': paymentMethod,
  };
  final docRef = await _firestore.collection('orders').add(orderData);
  return docRef.id;
}

Stream<List<app_order.Order>> getUserOrders(String userId) {   // ← prefix
  return _firestore
      .collection('orders')
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => app_order.Order.fromFirestore(doc))   // ← prefix
          .toList());
}

Future<app_order.Order?> getOrder(String orderId) async {   // ← prefix
  final doc = await _firestore.collection('orders').doc(orderId).get();
  if (doc.exists) return app_order.Order.fromFirestore(doc);   // ← prefix
  return null;
}

Future<void> updateOrderStatus(
    String orderId, app_order.OrderStatus status) async {   // ← prefix
  await _firestore
      .collection('orders')
      .doc(orderId)
      .update({'status': status.name});
}
}