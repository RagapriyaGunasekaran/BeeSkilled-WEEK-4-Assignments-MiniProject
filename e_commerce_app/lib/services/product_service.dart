import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all products
Stream<List<Product>> getProducts() {
  return _firestore
      .collection('products')
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList());
}

  // Get products by category
Stream<List<Product>> getProductsByCategory(String category) {
  return _firestore
      .collection('products')
      .where('category', isEqualTo: category)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList());
}

  // Get single product
  Future<Product?> getProduct(String productId) async {
    final doc =
        await _firestore.collection('products').doc(productId).get();
    if (doc.exists) return Product.fromFirestore(doc);
    return null;
  }

  // Search products
Future<List<Product>> searchProducts(String query) async {
  final snapshot = await _firestore
      .collection('products')
      .get();

  return snapshot.docs
      .map((doc) => Product.fromFirestore(doc))
      .where((product) =>
          product.name.toLowerCase().contains(query.toLowerCase()) ||
          product.category.toLowerCase().contains(query.toLowerCase()))
      .toList();
}
  // Get categories
  Future<List<String>> getCategories() async {
    final snapshot = await _firestore.collection('products').get();
    final categories = snapshot.docs
        .map((doc) => doc.data()['category'] as String? ?? '')
        .toSet()
        .toList();
    return categories;
  }

  
}