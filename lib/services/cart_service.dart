import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart.dart';

class CartService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Save cart to Firestore
  static Future<void> saveCart(List<CartItem> items, List<int> quantities) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      List<Map<String, dynamic>> cartData = [];
      for (int i = 0; i < items.length; i++) {
        cartData.add({
          'productId': items[i].id,
          'name': items[i].name,
          'price': items[i].price,
          'imageUrl': items[i].imageUrl,
          'quantity': quantities[i],
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
      
      await _firestore.collection('carts').doc(user.uid).set({
        'items': cartData,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Cart saved to Firestore');
    } catch (e) {
      print('Error saving cart: $e');
    }
  }
  
  // Load cart from Firestore
  static Future<Map<String, dynamic>> loadCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {'items': [], 'quantities': []};
    
    try {
      DocumentSnapshot doc = await _firestore.collection('carts').doc(user.uid).get();
      
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        List itemsData = data['items'] ?? [];
        
        List<CartItem> items = [];
        List<int> quantities = [];
        
        for (var item in itemsData) {
          items.add(CartItem(
            id: item['productId'],
            name: item['name'],
            price: (item['price'] as num).toDouble(),
            imageUrl: item['imageUrl'],
          ));
          quantities.add(item['quantity'] ?? 1);
        }
        
        print('✅ Cart loaded from Firestore: ${items.length} items');
        return {'items': items, 'quantities': quantities};
      }
    } catch (e) {
      print('Error loading cart: $e');
    }
    
    return {'items': [], 'quantities': []};
  }
  
  // Clear cart after order
  static Future<void> clearCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      await _firestore.collection('carts').doc(user.uid).delete();
      print('✅ Cart cleared from Firestore');
    } catch (e) {
      print('Error clearing cart: $e');
    }
  }
}