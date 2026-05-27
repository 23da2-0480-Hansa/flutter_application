import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart.dart';
import '../services/auth_service.dart';

class CheckoutScreen extends StatefulWidget {
  final double total;

  const CheckoutScreen({super.key, required this.total});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> with SingleTickerProviderStateMixin {
  // Luxury color scheme
  final Color primaryGold = const Color(0xFFB69B7C);
  final Color secondaryGold = const Color(0xFFD4B595);
  final Color darkBrown = const Color(0xFF2C1810);
  final Color lightBg = const Color(0xFFFAF6F1);
  final Color cream = const Color(0xFFF5E6D3);

  String paymentMethod = "cod";
  String address = "Enter Address";
  String phone = "Phone Number";
  String cardNumber = "";
  String cardHolder = "";
  String expiryDate = "";
  String cvv = "";
  
  bool _isProcessing = false;
  String? _orderId;

  // Animation controllers for success dialog
  late AnimationController _vanAnimationController;
  late Animation<double> _vanSlideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadUserSavedInfo();
    _vanAnimationController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    
    _vanSlideAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _vanAnimationController, curve: Curves.linear),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _vanAnimationController, curve: Curves.easeIn),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _vanAnimationController, curve: Curves.elasticOut),
    );
  }

  Future<void> _loadUserSavedInfo() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        
        if (userDoc.exists) {
          var data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            address = data['address'] ?? "Enter Address";
            phone = data['phone'] ?? "Phone Number";
          });
        }
      }
    } catch (e) {
      print('Error loading saved info: $e');
    }
  }

  @override
  void dispose() {
    _vanAnimationController.dispose();
    super.dispose();
  }

  void openInputDialog(String title, Function(String) onSave, {TextInputType keyboardType = TextInputType.text}) {
    TextEditingController controller = TextEditingController();
    controller.text = title == "Enter Address" && address != "Enter Address" ? address : 
                       title == "Enter Phone Number" && phone != "Phone Number" ? phone : "";

    showDialog(
      context: context,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isTablet = screenWidth > 600;

        return AlertDialog(
          title: Text(title, style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: isTablet ? 400 : null,
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryGold, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                onSave(controller.text);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
              child: const Text("Save"),
            ),
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  // Save order to Firebase
  Future<void> _saveOrderToFirebase() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      
      if (user == null) {
        throw Exception("Please login to place order");
      }

      _orderId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Create items list safely
      List<Map<String, dynamic>> itemsList = [];
      for (int i = 0; i < cartItems.length; i++) {
        var item = cartItems[i];
        int quantity = cartQuantities[i];
        itemsList.add({
          'id': item.id,
          'name': item.name,
          'price': item.price,
          'imageUrl': item.imageUrl,
          'quantity': quantity,
          'subtotal': double.parse((item.price * quantity).toStringAsFixed(2)),
        });
      }
      
      Map<String, dynamic> orderData = {
        'userId': user.uid,
        'userEmail': user.email ?? 'No email',
        'userName': user.displayName ?? user.email?.split('@').first ?? 'User',
        'orderId': _orderId,
        'orderDate': FieldValue.serverTimestamp(),
        'orderDateReadable': DateTime.now().toString(),
        'items': itemsList,
        'totalAmount': widget.total,
        'itemCount': cartItems.length,
        'paymentMethod': paymentMethod == 'cod' ? 'Cash on Delivery' : 'Card Payment',
        'paymentStatus': paymentMethod == 'cod' ? 'pending' : 'paid',
        'shippingAddress': address,
        'phoneNumber': phone,
        'status': 'pending',
        'orderStatus': 'confirmed',
        'deliveryStatus': 'Order Confirmed',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (paymentMethod == 'card' && cardNumber.isNotEmpty) {
        orderData['cardDetails'] = {
          'last4Digits': cardNumber.length >= 4 ? cardNumber.substring(cardNumber.length - 4) : cardNumber,
          'cardHolder': cardHolder,
          'expiryDate': expiryDate,
        };
      }

      // Save to orders collection
      await FirebaseFirestore.instance.collection('orders').add(orderData);
      
      // Also save to user's subcollection for quick access
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('userOrders')
          .doc(_orderId)
          .set(orderData);
      
      // Clear cart from Firebase after order
      await FirebaseFirestore.instance.collection('carts').doc(user.uid).delete();
      
      // Clear local cart
      cartItems.clear();
      cartQuantities.clear();
      
    } catch (e) {
      print('Error saving order: $e');
      throw Exception("Failed to save order: ${e.toString()}");
    }
  }

  Future<void> _processOrder(BuildContext context) async {
    // Validate address
    if (address == "Enter Address" || address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your shipping address")),
      );
      return;
    }
    
    // Validate phone
    if (phone == "Phone Number" || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your phone number")),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      await _saveOrderToFirebase();
      if (mounted) {
        _showPaymentSuccessDialog(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order failed: ${e.toString().replaceFirst('Exception: ', '')}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  void _showCardPaymentDialog(BuildContext context) {
    TextEditingController cardController = TextEditingController();
    TextEditingController holderController = TextEditingController();
    TextEditingController expiryController = TextEditingController();
    TextEditingController cvvController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isTablet = screenWidth > 600;

        return AlertDialog(
          title: Text("Card Payment", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: isTablet ? 450 : 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [primaryGold, secondaryGold]),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.credit_card, color: Colors.white, size: 30),
                          Text("ROYAL MART", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text("**** **** **** 1234", style: TextStyle(color: Colors.white, fontSize: isTablet ? 18 : 16, letterSpacing: 2)),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: cardController,
                  decoration: InputDecoration(
                    labelText: "Card Number",
                    prefixIcon: Icon(Icons.credit_card, color: primaryGold),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: holderController,
                  decoration: InputDecoration(
                    labelText: "Card Holder Name",
                    prefixIcon: Icon(Icons.person_outline, color: primaryGold),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: expiryController,
                        decoration: InputDecoration(
                          labelText: "MM/YY",
                          prefixIcon: Icon(Icons.calendar_today, color: primaryGold, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        maxLength: 5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: cvvController,
                        decoration: InputDecoration(
                          labelText: "CVV",
                          prefixIcon: Icon(Icons.lock_outline, color: primaryGold, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                if (cardController.text.length < 13) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter valid card number")),
                  );
                  return;
                }
                if (holderController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter card holder name")),
                  );
                  return;
                }
                setState(() {
                  cardNumber = cardController.text;
                  cardHolder = holderController.text;
                  expiryDate = expiryController.text;
                  cvv = cvvController.text;
                });
                Navigator.pop(context);
                await _processOrder(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
              child: Text("Pay \$${widget.total.toStringAsFixed(2)}"),
            ),
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  void _showPaymentSuccessDialog(BuildContext context) {
    _vanAnimationController.repeat();
    
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: isTablet ? 450 : 350,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          size: 60,
                          color: Colors.green,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      Text(
                        "ORDER PLACED!",
                        style: TextStyle(
                          fontSize: isTablet ? 24 : 20,
                          fontWeight: FontWeight.bold,
                          color: darkBrown,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Your order has been confirmed",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: cream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryGold.withOpacity(0.3)),
                  ),
                  child: Text(
                    "Order ID: #${_orderId?.substring(8, 13) ?? 'XXXX'}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: darkBrown,
                      fontSize: isTablet ? 16 : 14,
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                SizedBox(
                  height: 100,
                  child: AnimatedBuilder(
                    animation: _vanAnimationController,
                    builder: (context, child) {
                      return Stack(
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 20,
                            child: Container(
                              height: 3,
                              color: Colors.grey.shade300,
                            ),
                          ),
                          Positioned(
                            left: (_vanSlideAnimation.value * screenWidth),
                            bottom: 5,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [primaryGold, secondaryGold],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 5,
                                    offset: const Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.local_shipping, size: 35, color: Colors.white),
                                  SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text("Your Order is on the Way!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                      Text("Delivery in 3-5 days", style: TextStyle(color: Colors.white70, fontSize: 10)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 15),
                
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cream,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text("Delivery Address", style: TextStyle(fontWeight: FontWeight.w600, color: darkBrown)),
                            const SizedBox(height: 5),
                            Text(address, style: TextStyle(fontSize: 12, color: Colors.grey.shade600), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(8)),
                              child: Column(
                                children: [
                                  Text("Items", style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                  Text("${cartItems.length}", style: TextStyle(fontWeight: FontWeight.bold, color: darkBrown)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(8)),
                              child: Column(
                                children: [
                                  Text("Payment", style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                  Text(paymentMethod == "cod" ? "COD" : "Card", style: TextStyle(fontWeight: FontWeight.bold, color: darkBrown)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(8)),
                              child: Column(
                                children: [
                                  Text("Total Paid", style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                  Text("\$${widget.total.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, color: primaryGold)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      _vanAnimationController.stop();
                      Navigator.pop(context); // Close dialog
                      Navigator.pop(context); // Go back to cart
                      Navigator.pop(context); // Go back to home
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGold,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("CONTINUE SHOPPING", style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    // Check if cart is empty
    if (cartItems.isEmpty) {
      return Scaffold(
        backgroundColor: lightBg,
        appBar: AppBar(
          title: const Text("Checkout"),
          backgroundColor: Colors.white,
          elevation: 2,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: darkBrown),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade300),
              const SizedBox(height: 20),
              Text(
                "Your cart is empty",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: darkBrown),
              ),
              const SizedBox(height: 10),
              Text(
                "Add items to proceed to checkout",
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
                child: const Text("Continue Shopping"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primaryGold, secondaryGold]),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: const Icon(Icons.workspace_premium, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFD4B595), Color(0xFFB69B7C), Color(0xFF8B6914)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: const Text("ROYAL MART", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: darkBrown), onPressed: () => Navigator.pop(context)),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(isTablet ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary
                  Container(
                    padding: EdgeInsets.all(isTablet ? 16 : 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(10)),
                          child: Icon(Icons.shopping_bag_outlined, color: primaryGold),
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Order Summary", style: TextStyle(fontSize: isTablet ? 14 : 12, color: Colors.grey.shade600)),
                            Text("${cartItems.length} items", style: TextStyle(fontSize: isTablet ? 12 : 11, color: darkBrown)),
                          ],
                        ),
                        const Spacer(),
                        Text("\$${widget.total.toStringAsFixed(2)}", style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.bold, color: primaryGold)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text("SHIPPING ADDRESS", style: TextStyle(fontSize: isTablet ? 16 : 14, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 0.5)),
                  const SizedBox(height: 12),

                  GestureDetector(
                    onTap: () => openInputDialog("Enter Address", (value) => setState(() => address = value)),
                    child: Container(
                      padding: EdgeInsets.all(isTablet ? 16 : 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: address == "Enter Address" ? cream : primaryGold),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.location_on_outlined, color: primaryGold),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Delivery Address", style: TextStyle(fontSize: isTablet ? 12 : 10, color: Colors.grey.shade600)),
                                Text(address, style: TextStyle(fontSize: isTablet ? 14 : 12, fontWeight: address == "Enter Address" ? FontWeight.normal : FontWeight.w600, color: address == "Enter Address" ? Colors.grey.shade500 : darkBrown)),
                              ],
                            ),
                          ),
                          Icon(Icons.edit_outlined, color: primaryGold),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  GestureDetector(
                    onTap: () => openInputDialog("Enter Phone Number", (value) => setState(() => phone = value), keyboardType: TextInputType.phone),
                    child: Container(
                      padding: EdgeInsets.all(isTablet ? 16 : 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: phone == "Phone Number" ? cream : primaryGold),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.phone_outlined, color: primaryGold),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Phone Number", style: TextStyle(fontSize: isTablet ? 12 : 10, color: Colors.grey.shade600)),
                                Text(phone, style: TextStyle(fontSize: isTablet ? 14 : 12, fontWeight: phone == "Phone Number" ? FontWeight.normal : FontWeight.w600, color: phone == "Phone Number" ? Colors.grey.shade500 : darkBrown)),
                              ],
                            ),
                          ),
                          Icon(Icons.edit_outlined, color: primaryGold),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text("PAYMENT METHOD", style: TextStyle(fontSize: isTablet ? 16 : 14, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 0.5)),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        RadioListTile(
                          title: Text("Cash on Delivery", style: TextStyle(fontSize: isTablet ? 14 : 13, color: darkBrown)),
                          subtitle: Text("Pay when you receive", style: TextStyle(fontSize: isTablet ? 12 : 11, color: Colors.grey.shade600)),
                          value: "cod",
                          groupValue: paymentMethod,
                          activeColor: primaryGold,
                          onChanged: (value) => setState(() => paymentMethod = value!),
                        ),
                        Divider(color: cream, height: 1),
                        RadioListTile(
                          title: Text("Card Payment", style: TextStyle(fontSize: isTablet ? 14 : 13, color: darkBrown)),
                          subtitle: Text("Credit / Debit Card", style: TextStyle(fontSize: isTablet ? 12 : 11, color: Colors.grey.shade600)),
                          value: "card",
                          groupValue: paymentMethod,
                          activeColor: primaryGold,
                          onChanged: (value) => setState(() => paymentMethod = value!),
                        ),
                      ],
                    ),
                  ),

                  if (paymentMethod == "card" && cardNumber.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(isTablet ? 12 : 10),
                      decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Icon(Icons.credit_card, color: primaryGold),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Card ending in ${cardNumber.substring(cardNumber.length - 4)}", style: TextStyle(fontWeight: FontWeight.w600, color: darkBrown)),
                                Text(cardHolder, style: TextStyle(fontSize: isTablet ? 12 : 10, color: Colors.grey.shade600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  Container(
                    padding: EdgeInsets.all(isTablet ? 16 : 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Total Amount", style: TextStyle(fontSize: isTablet ? 14 : 12, color: Colors.grey.shade600)),
                            Text("\$${widget.total.toStringAsFixed(2)}", style: TextStyle(fontSize: isTablet ? 22 : 20, fontWeight: FontWeight.bold, color: primaryGold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(children: [Expanded(child: Text("Shipping: Free", style: TextStyle(color: Colors.green, fontSize: isTablet ? 12 : 10)))]),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          height: isTablet ? 50 : 45,
                          child: ElevatedButton(
                            onPressed: _isProcessing ? null : () {
                              if (address == "Enter Address" || phone == "Phone Number") {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Please fill in all details")),
                                );
                                return;
                              }
                              if (paymentMethod == "card") {
                                _showCardPaymentDialog(context);
                              } else {
                                _processOrder(context);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGold,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: _isProcessing
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(paymentMethod == "cod" ? "PLACE ORDER" : "PAY NOW", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1)),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward, size: 18),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB69B7C))),
                    SizedBox(height: 20),
                    Text("Processing your order...", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}