import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FirebaseService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  // Get current user
  User? get currentUser => _auth.currentUser;
  
  // Get user ID
  String get userId => currentUser?.uid ?? '';
  
  // ============ CART METHODS ============
  
  // Save cart to Firebase
  Future<void> saveCart(List<Map<String, dynamic>> items) async {
    if (userId.isEmpty) return;
    try {
      await _firestore.collection('carts').doc(userId).set({
        'items': items,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving cart: $e');
    }
  }
  
  // Get cart from Firebase
  Future<List<Map<String, dynamic>>> getCart() async {
    if (userId.isEmpty) return [];
    try {
      DocumentSnapshot doc = await _firestore.collection('carts').doc(userId).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        return List<Map<String, dynamic>>.from(data['items'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error getting cart: $e');
      return [];
    }
  }
  
  // Clear cart
  Future<void> clearCart() async {
    if (userId.isEmpty) return;
    try {
      await _firestore.collection('carts').doc(userId).delete();
    } catch (e) {
      print('Error clearing cart: $e');
    }
  }
  
  // ============ WISHLIST METHODS ============
  
  // Add to wishlist
  Future<void> addToWishlist(Map<String, dynamic> product) async {
    if (userId.isEmpty) return;
    try {
      DocumentReference ref = _firestore.collection('wishlist').doc(userId);
      DocumentSnapshot doc = await ref.get();
      
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        List items = data['items'] ?? [];
        // Check if already exists
        bool exists = items.any((item) => item['id'] == product['id']);
        if (!exists) {
          items.add(product);
          await ref.update({'items': items, 'updatedAt': FieldValue.serverTimestamp()});
        }
      } else {
        await ref.set({
          'items': [product],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error adding to wishlist: $e');
    }
  }
  
  // Get wishlist
  Future<List<Map<String, dynamic>>> getWishlist() async {
    if (userId.isEmpty) return [];
    try {
      DocumentSnapshot doc = await _firestore.collection('wishlist').doc(userId).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        return List<Map<String, dynamic>>.from(data['items'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error getting wishlist: $e');
      return [];
    }
  }
  
  // Remove from wishlist
  Future<void> removeFromWishlist(String productId) async {
    if (userId.isEmpty) return;
    try {
      DocumentReference ref = _firestore.collection('wishlist').doc(userId);
      DocumentSnapshot doc = await ref.get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        List items = data['items'] ?? [];
        items.removeWhere((item) => item['id'] == productId);
        await ref.update({'items': items, 'updatedAt': FieldValue.serverTimestamp()});
      }
    } catch (e) {
      print('Error removing from wishlist: $e');
    }
  }
  
  // ============ ORDER METHODS ============
  
  // Place order
  Future<void> placeOrder(Map<String, dynamic> orderData) async {
    try {
      await _firestore.collection('orders').add({
        ...orderData,
        'userId': userId,
        'orderDate': FieldValue.serverTimestamp(),
        'status': 'pending',
        'paymentStatus': 'pending',
      });
    } catch (e) {
      throw Exception('Failed to place order: $e');
    }
  }
  
  // Get user orders
  Future<List<Map<String, dynamic>>> getUserOrders() async {
    if (userId.isEmpty) return [];
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('orderDate', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'total': data['totalAmount'] ?? 0,
          'status': data['status'] ?? 'pending',
          'date': data['orderDate'] != null 
              ? (data['orderDate'] as Timestamp).toDate()
              : DateTime.now(),
          'items': data['items'] ?? [],
        };
      }).toList();
    } catch (e) {
      print('Error getting orders: $e');
      return [];
    }
  }
  
  // ============ REVIEW METHODS ============
  
  // Add review
  Future<void> addReview(Map<String, dynamic> reviewData) async {
    try {
      await _firestore.collection('reviews').add({
        ...reviewData,
        'userId': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'helpful': 0,
      });
    } catch (e) {
      throw Exception('Failed to add review: $e');
    }
  }
  
  // Get product reviews
  Stream<QuerySnapshot> getProductReviews(String productId) {
    return _firestore
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
  
  // Get average rating for product
  Future<double> getAverageRating(String productId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('reviews')
          .where('productId', isEqualTo: productId)
          .get();
      
      if (snapshot.docs.isEmpty) return 0;
      
      double total = 0;
      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        total += (data['rating'] ?? 0).toDouble();
      }
      return total / snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }
  
  // ============ USER PROFILE METHODS ============
  
  // Get user profile
  Future<Map<String, dynamic>> getUserProfile() async {
    if (userId.isEmpty) return {};
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return {};
    } catch (e) {
      print('Error getting user profile: $e');
      return {};
    }
  }
  
  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (userId.isEmpty) return;
    try {
      await _firestore.collection('users').doc(userId).update(data);
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }
  
  // Create user profile (for new registrations)
  Future<void> createUserProfile(Map<String, dynamic> data) async {
    if (userId.isEmpty) return;
    try {
      await _firestore.collection('users').doc(userId).set({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to create profile: $e');
    }
  }
  
  // ============ PRODUCT METHODS ============
  
  // Get all products
  Stream<List<Map<String, dynamic>>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'price': data['price'] ?? 0,
          'imageUrl': data['imageUrl'] ?? '',
          'category': data['category'] ?? 'All',
          'description': data['description'] ?? '',
          'originalPrice': data['originalPrice'],
          'discount': data['discount'],
          'stock': data['stock'] ?? 0,
        };
      }).toList();
    });
  }
  
  // Get products by category
  Future<List<Map<String, dynamic>>> getProductsByCategory(String category) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('category', isEqualTo: category)
          .get();
      
      return snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'price': data['price'] ?? 0,
          'imageUrl': data['imageUrl'] ?? '',
          'category': data['category'] ?? '',
          'description': data['description'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error getting products by category: $e');
      return [];
    }
  }
  
  // Get single product
  Future<Map<String, dynamic>?> getProductById(String productId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('products').doc(productId).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'price': data['price'] ?? 0,
          'imageUrl': data['imageUrl'] ?? '',
          'category': data['category'] ?? '',
          'description': data['description'] ?? '',
          'originalPrice': data['originalPrice'],
          'discount': data['discount'],
        };
      }
      return null;
    } catch (e) {
      print('Error getting product: $e');
      return null;
    }
  }
  
  // ============ HELPER METHODS ============
  
  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
  
  String getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No user found with this email';
        case 'wrong-password':
          return 'Wrong password. Please try again';
        case 'email-already-in-use':
          return 'Email already in use. Please login instead';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters';
        case 'invalid-email':
          return 'Invalid email format';
        case 'network-request-failed':
          return 'Network error. Check your connection';
        default:
          return error.message ?? 'Authentication failed';
      }
    }
    return 'Something went wrong. Please try again';
  }
}