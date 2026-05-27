import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReviewService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Add a review
  static Future<bool> addReview({
    required String productId,
    required String productName,
    required double rating,
    required String comment,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;
      
      await _firestore.collection('reviews').add({
        'userId': user.uid,
        'userName': user.displayName ?? user.email?.split('@').first ?? 'User',
        'userEmail': user.email,
        'productId': productId,
        'productName': productName,
        'rating': rating,
        'comment': comment,
        'review': comment,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      // Also update product's average rating
      await _updateProductRating(productId);
      
      return true;
    } catch (e) {
      print('Error adding review: $e');
      return false;
    }
  }
  
  // Get reviews for a specific product
  static Stream<QuerySnapshot> getProductReviews(String productId) {
    return _firestore
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
  
  // Get all reviews by current user
  static Future<List<Map<String, dynamic>>> getUserReviews() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return [];
      
      final snapshot = await _firestore
          .collection('reviews')
          .where('userId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'productId': data['productId'] ?? '',
          'product': data['productName'] ?? 'Product',
          'rating': data['rating'] ?? 5,
          'review': data['comment'] ?? data['review'] ?? '',
          'date': data['createdAt'] != null 
              ? (data['createdAt'] as Timestamp).toDate().toString().split(' ')[0]
              : DateTime.now().toString().split(' ')[0],
        };
      }).toList();
    } catch (e) {
      print('Error loading user reviews: $e');
      return [];
    }
  }
  
  // Update product's average rating
  static Future<void> _updateProductRating(String productId) async {
    try {
      final reviewsSnapshot = await _firestore
          .collection('reviews')
          .where('productId', isEqualTo: productId)
          .get();
      
      if (reviewsSnapshot.docs.isEmpty) return;
      
      double totalRating = 0;
      for (var doc in reviewsSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        totalRating += (data['rating'] ?? 0);
      }
      
      double averageRating = totalRating / reviewsSnapshot.docs.length;
      int reviewCount = reviewsSnapshot.docs.length;
      
      await _firestore.collection('products').doc(productId).update({
        'averageRating': averageRating,
        'reviewCount': reviewCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating product rating: $e');
    }
  }
  
  // Update a review
  static Future<bool> updateReview(String reviewId, double rating, String comment) async {
    try {
      await _firestore.collection('reviews').doc(reviewId).update({
        'rating': rating,
        'comment': comment,
        'review': comment,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      // Get productId from review
      final reviewDoc = await _firestore.collection('reviews').doc(reviewId).get();
      if (reviewDoc.exists) {
        var data = reviewDoc.data() as Map<String, dynamic>;
        await _updateProductRating(data['productId']);
      }
      
      return true;
    } catch (e) {
      print('Error updating review: $e');
      return false;
    }
  }
  
  // Delete a review
  static Future<bool> deleteReview(String reviewId) async {
    try {
      // Get productId before deleting
      final reviewDoc = await _firestore.collection('reviews').doc(reviewId).get();
      String? productId;
      if (reviewDoc.exists) {
        var data = reviewDoc.data() as Map<String, dynamic>;
        productId = data['productId'];
      }
      
      await _firestore.collection('reviews').doc(reviewId).delete();
      
      // Update product rating after deletion
      if (productId != null) {
        await _updateProductRating(productId);
      }
      
      return true;
    } catch (e) {
      print('Error deleting review: $e');
      return false;
    }
  }
}