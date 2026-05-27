import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart.dart';
import 'checkout_screen.dart';
import '../services/auth_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}



class _CartScreenState extends State<CartScreen> {
  // Luxury color scheme
  final Color primaryGold = const Color(0xFFB69B7C);
  final Color secondaryGold = const Color(0xFFD4B595);
  final Color darkBrown = const Color(0xFF2C1810);
  final Color lightBg = const Color(0xFFFAF6F1);
  final Color cream = const Color(0xFFF5E6D3);
  
  bool _isLoading = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    if (user != null) {
      setState(() {
        _userId = user.uid;
      });
      await _loadCartFromFirebase();
    }
  }

  // Load cart from Firebase
  Future<void> _loadCartFromFirebase() async {
    if (_userId == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final cartDoc = await FirebaseFirestore.instance
          .collection('carts')
          .doc(_userId)
          .get();

      if (cartDoc.exists) {
        var data = cartDoc.data() as Map<String, dynamic>;
        List<dynamic> items = data['items'] ?? [];
        
        setState(() {
          cartItems.clear();
          cartQuantities.clear();
          
          for (var item in items) {
            CartItem cartItem = CartItem(
              id: item['id'] ?? '',
              name: item['name'] ?? '',
              price: (item['price'] ?? 0).toDouble(),
              imageUrl: item['imageUrl'] ?? '',
            );
            cartItems.add(cartItem);
            cartQuantities.add(item['quantity'] ?? 1);
          }
        });
      }
    } catch (e) {
      print('Error loading cart: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Save cart to Firebase
  Future<void> _saveCartToFirebase() async {
    if (_userId == null) return;

    try {
      List<Map<String, dynamic>> cartData = [];
      for (int i = 0; i < cartItems.length; i++) {
        cartData.add({
          'id': cartItems[i].id,
          'name': cartItems[i].name,
          'price': cartItems[i].price,
          'imageUrl': cartItems[i].imageUrl,
          'quantity': cartQuantities[i],
        });
      }

      await FirebaseFirestore.instance.collection('carts').doc(_userId).set({
        'items': cartData,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  void _updateQuantity(int index, int newQuantity) {
    setState(() {
      if (newQuantity >= 1) {
        cartQuantities[index] = newQuantity;
      }
    });
    _saveCartToFirebase();
  }

  void _removeItem(int index) {
    setState(() {
      cartItems.removeAt(index);
      cartQuantities.removeAt(index);
    });
    _saveCartToFirebase();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Item removed from cart"),
        backgroundColor: Color(0xFFB69B7C),
      ),
    );
  }

  double _calculateTotal() {
    double sum = 0;
    for (int i = 0; i < cartItems.length; i++) {
      sum += cartItems[i].price * cartQuantities[i];
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryGold, secondaryGold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryGold.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.workspace_premium,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFD4B595), Color(0xFFB69B7C), Color(0xFF8B6914)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: const Text(
                "ROYAL MART",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: primaryGold.withOpacity(0.2),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: darkBrown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB69B7C)),
              ),
            )
          : cartItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: cream,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          size: isTablet ? 120 : 80,
                          color: primaryGold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Your cart is empty",
                        style: TextStyle(
                          fontSize: isTablet ? 24 : 20,
                          fontWeight: FontWeight.w600,
                          color: darkBrown,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Explore our collection and add items",
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGold,
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 40 : 30,
                            vertical: isTablet ? 20 : 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          "Continue Shopping",
                          style: TextStyle(
                            fontSize: isTablet ? 18 : 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.all(isTablet ? 24 : 16),
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final item = cartItems[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: EdgeInsets.all(isTablet ? 20 : 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryGold.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Product Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Container(
                                    width: isTablet ? 120 : 80,
                                    height: isTablet ? 120 : 80,
                                    color: cream,
                                    child: item.imageUrl.startsWith('http')
                                        ? Image.network(
                                            item.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Center(
                                                child: Icon(
                                                  Icons.image_not_supported,
                                                  color: primaryGold,
                                                  size: isTablet ? 40 : 30,
                                                ),
                                              );
                                            },
                                          )
                                        : Image.asset(
                                            item.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Center(
                                                child: Icon(
                                                  Icons.image_not_supported,
                                                  color: primaryGold,
                                                  size: isTablet ? 40 : 30,
                                                ),
                                              );
                                            },
                                          ),
                                  ),
                                ),
                                SizedBox(width: isTablet ? 20 : 16),
                                
                                // Product Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: TextStyle(
                                          fontSize: isTablet ? 20 : 16,
                                          fontWeight: FontWeight.w600,
                                          color: darkBrown,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "\$${item.price.toStringAsFixed(2)}",
                                        style: TextStyle(
                                          fontSize: isTablet ? 18 : 16,
                                          color: primaryGold,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      
                                      // Quantity Controls
                                      Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(color: cream),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: Icon(Icons.remove, size: isTablet ? 22 : 18),
                                              onPressed: () {
                                                _updateQuantity(index, cartQuantities[index] - 1);
                                              },
                                              color: primaryGold,
                                            ),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: isTablet ? 20 : 15,
                                              ),
                                              child: Text(
                                                "${cartQuantities[index]}",
                                                style: TextStyle(
                                                  fontSize: isTablet ? 18 : 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: darkBrown,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.add, size: isTablet ? 22 : 18),
                                              onPressed: () {
                                                _updateQuantity(index, cartQuantities[index] + 1);
                                              },
                                              color: primaryGold,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                
                                // Delete Button
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Colors.grey.shade400,
                                    size: isTablet ? 28 : 24,
                                  ),
                                  onPressed: () => _removeItem(index),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // Bottom Checkout Bar
                    Container(
                      padding: EdgeInsets.all(isTablet ? 24 : 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                        boxShadow: [
                          BoxShadow(
                            color: primaryGold.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Total Amount",
                                  style: TextStyle(
                                    fontSize: isTablet ? 16 : 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  "\$${_calculateTotal().toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 28 : 24,
                                    fontWeight: FontWeight.bold,
                                    color: darkBrown,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Shipping: Free",
                                  style: TextStyle(
                                    fontSize: isTablet ? 12 : 10,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CheckoutScreen(total: _calculateTotal()),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGold,
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 40 : 30,
                                vertical: isTablet ? 20 : 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: Text(
                              "Checkout",
                              style: TextStyle(
                                fontSize: isTablet ? 18 : 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}