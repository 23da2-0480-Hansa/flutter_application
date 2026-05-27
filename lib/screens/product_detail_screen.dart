import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import '../models/cart.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // Luxury color scheme
  final Color primaryGold = const Color(0xFFB69B7C);
  final Color secondaryGold = const Color(0xFFD4B595);
  final Color darkBrown = const Color(0xFF2C1810);
  final Color lightBg = const Color(0xFFFAF6F1);
  final Color cream = const Color(0xFFF5E6D3);

  String selectedSize = "M";
  Color selectedColor = const Color(0xFFB69B7C);
  int quantity = 1;
  bool isFavorite = false;
  bool _isLoading = false;
  String? _userId;

  // Reviews list
  List<Map<String, dynamic>> reviews = [];

  @override
  void initState() {
    super.initState();
    _getCurrentUser();
    _loadReviews();
    _checkIfInWishlist();
  }

  Future<void> _getCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _userId = user.uid;
      });
      await _checkIfInWishlist();
    }
  }

  Future<void> _loadReviews() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('reviews')
          .where('productId', isEqualTo: widget.product.id)
          .orderBy('createdAt', descending: true)
          .get();

      List<Map<String, dynamic>> fetchedReviews = [];
      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        fetchedReviews.add({
          'id': doc.id,
          'name': data['userName'] ?? 'User',
          'rating': data['rating'] ?? 5,
          'date': data['createdAt'] != null
              ? _formatDate((data['createdAt'] as Timestamp).toDate())
              : _formatDate(DateTime.now()),
          'comment': data['comment'] ?? '',
          'avatar': (data['userName'] ?? 'U').substring(0, 1).toUpperCase(),
        });
      }

      setState(() {
        reviews = fetchedReviews;
      });
    } catch (e) {
      print('Error loading reviews: $e');
      setState(() {
        reviews = _getSampleReviews();
      });
    }
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  List<Map<String, dynamic>> _getSampleReviews() {
    return [
      {
        "name": "Hansa Fawzer",
        "rating": 5,
        "date": "2026-02-01",
        "comment": "Absolutely love this product! The quality is amazing and it fits perfectly.",
        "avatar": "H",
        "image": "assets/images/hns.jpg",
      },
      {
        "name": "Azmar Azeezul Rahman",
        "rating": 4,
        "date": "2025-03-10",
        "comment": "Great product, very stylish. Shipping was fast.",
        "avatar": "A",
        "image": "assets/images/azma.jpeg",
      },
      {
        "name": "Sara Maryam",
        "rating": 5,
        "date": "2026-03-05",
        "comment": "Exceeded my expectations! The material is premium.",
        "avatar": "S",
        "image": "assets/images/hns1.jpg",
      },
      {
        "name": "Mohamed Maslama",
        "rating": 4,
        "date": "2026-05-31",
        "comment": "Good quality product. Happy with my purchase.",
        "avatar": "M",
        "image": "assets/images/ms.png",
      },
    ];
  }

  Future<void> _checkIfInWishlist() async {
    if (_userId == null) return;

    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('wishlist')
          .doc(_userId)
          .get();

      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        List items = List.from(data['items'] ?? []);
        setState(() {
          isFavorite = items.any((item) => item['productId'] == widget.product.id);
        });
      }
    } catch (e) {
      print('Error checking wishlist: $e');
    }
  }

  Future<void> _toggleWishlist() async {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to add to wishlist")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      DocumentReference wishlistRef = FirebaseFirestore.instance
          .collection('wishlist')
          .doc(_userId);
      
      DocumentSnapshot doc = await wishlistRef.get();
      
      if (isFavorite) {
        // Remove from wishlist
        if (doc.exists) {
          var data = doc.data() as Map<String, dynamic>;
          List items = List.from(data['items'] ?? []);
          items.removeWhere((item) => item['productId'] == widget.product.id);
          await wishlistRef.update({'items': items, 'updatedAt': FieldValue.serverTimestamp()});
        }
        setState(() {
          isFavorite = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Removed from wishlist"), backgroundColor: Color(0xFFB69B7C)),
        );
      } else {
        // Add to wishlist
        Map<String, dynamic> productData = {
          'productId': widget.product.id,
          'name': widget.product.name,
          'price': widget.product.price,
          'imageUrl': widget.product.image,
          'category': widget.product.category,
        };
        
        if (doc.exists) {
          var data = doc.data() as Map<String, dynamic>;
          List items = List.from(data['items'] ?? []);
          items.add(productData);
          await wishlistRef.update({'items': items, 'updatedAt': FieldValue.serverTimestamp()});
        } else {
          await wishlistRef.set({
            'items': [productData],
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        setState(() {
          isFavorite = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Added to wishlist"), backgroundColor: Color(0xFFB69B7C)),
        );
      }
    } catch (e) {
      print('Error toggling wishlist: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please login to add to wishlist"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveCartToFirebase() async {
    if (_userId == null) return;

    try {
      List<Map<String, dynamic>> cartData = [];
      for (int i = 0; i < cartItems.length; i++) {
        cartData.add({
          'productId': cartItems[i].id,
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

  void addToCart() async {
    // Create a CartItem from Product
    CartItem cartItem = CartItem(
      id: widget.product.id,
      name: widget.product.name,
      price: widget.product.price,
      imageUrl: widget.product.image,
    );
    
    int existingIndex = cartItems.indexWhere((item) => item.id == widget.product.id);
    
    setState(() {
      if (existingIndex >= 0) {
        cartQuantities[existingIndex] += quantity;
      } else {
        cartItems.add(cartItem);
        cartQuantities.add(quantity);
      }
    });
    
    // Save to Firebase
    await _saveCartToFirebase();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${widget.product.name} added to cart!"),
        backgroundColor: primaryGold,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: "VIEW CART",
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
  }

  void buyNow() async {
    // Create a CartItem from Product
    CartItem cartItem = CartItem(
      id: widget.product.id,
      name: widget.product.name,
      price: widget.product.price,
      imageUrl: widget.product.image,
    );
    
    int existingIndex = cartItems.indexWhere((item) => item.id == widget.product.id);
    
    setState(() {
      if (existingIndex >= 0) {
        cartQuantities[existingIndex] += quantity;
      } else {
        cartItems.add(cartItem);
        cartQuantities.add(quantity);
      }
    });
    
    // Save to Firebase
    await _saveCartToFirebase();
    
    double total = widget.product.price * quantity;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CheckoutScreen(total: total)),
    );
  }

  // Helper method to build product image (supports both network and asset images)
  Widget _buildProductImage() {
    final String imagePath = widget.product.image;
    
    // Check if image path is empty
    if (imagePath.isEmpty) {
      return _buildPlaceholderImage();
    }
    
    // Check if it's a network image
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          print('Network image error: $imagePath');
          return _buildPlaceholderImage();
        },
      );
    }
    
    // Check if it's an asset image
    return Image.asset(
      imagePath,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        print('Asset image error: $imagePath');
        return _buildPlaceholderImage();
      },
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: cream,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported, size: 50, color: primaryGold),
            const SizedBox(height: 10),
            Text("Image not available", style: TextStyle(color: primaryGold)),
          ],
        ),
      ),
    );
  }

  // Helper methods for stock status
  Color _getStockStatusColor(Product product) {
    if (product.stock == null) return Colors.green;
    if (product.stock! > 10) return Colors.green;
    if (product.stock! > 0) return Colors.orange;
    return Colors.red;
  }

  String _getStockStatusText(Product product) {
    if (product.stock == null) return "In Stock";
    if (product.stock! > 10) return "In Stock";
    if (product.stock! > 0) return "Only ${product.stock} left";
    return "Out of Stock";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: darkBrown),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryGold.withOpacity(0.2),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : primaryGold,
              ),
              onPressed: _toggleWishlist,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB69B7C)),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PRODUCT IMAGE - Using helper method
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isTablet ? 10 : 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [primaryGold.withOpacity(0.3), cream.withOpacity(0.5)],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: screenWidth * 0.45,
                        height: screenWidth * 0.45,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [primaryGold.withOpacity(0.45), cream]),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(color: primaryGold.withOpacity(0.9), blurRadius: 20, offset: const Offset(0, 8)),
                          ],
                          border: Border.all(color: primaryGold.withOpacity(0.5), width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(23),
                          child: _buildProductImage(),
                        ),
                      ),
                    ),
                  ),
                  
                  // PRODUCT DETAILS
                  Container(
                    padding: EdgeInsets.all(isTablet ? 24 : 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      boxShadow: [
                        BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Name and Price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.product.name,
                                    style: TextStyle(fontSize: isTablet ? 28 : 24, fontWeight: FontWeight.bold, color: darkBrown),
                                  ),
                                  const SizedBox(height: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                      widget.product.category,
                                      style: TextStyle(color: primaryGold, fontSize: isTablet ? 14 : 12, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(15)),
                              child: Text(
                                "\$${widget.product.price.toStringAsFixed(2)}",
                                style: TextStyle(color: primaryGold, fontSize: isTablet ? 24 : 20, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // Rating
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, color: Colors.amber, size: isTablet ? 22 : 18),
                              const SizedBox(width: 5),
                              Text("4.8", style: TextStyle(fontWeight: FontWeight.bold, fontSize: isTablet ? 16 : 14, color: darkBrown)),
                              Text(" (${reviews.length} reviews)", style: TextStyle(fontSize: isTablet ? 14 : 12, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Description
                        Text("DESCRIPTION", style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 0.5)),
                        const SizedBox(height: 8),
                        Text(
                          widget.product.description.isNotEmpty 
                              ? widget.product.description 
                              : "Stylish and comfortable ${widget.product.name.toLowerCase()} for ${widget.product.category.toLowerCase()}. Made with premium quality materials.",
                          style: TextStyle(fontSize: isTablet ? 16 : 14, color: Colors.grey.shade700, height: 1.5),
                        ),
                        const SizedBox(height: 25),
                        
                        // Size Selection
                        Text("SELECT SIZE", style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 0.5)),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ["S", "M", "L", "XL", "XXL"].map((size) {
                              return GestureDetector(
                                onTap: () => setState(() => selectedSize = size),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: EdgeInsets.all(isTablet ? 16 : 12),
                                  decoration: BoxDecoration(
                                    gradient: selectedSize == size ? LinearGradient(colors: [primaryGold, secondaryGold]) : null,
                                    color: selectedSize == size ? null : cream,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: selectedSize == size ? [BoxShadow(color: primaryGold.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))] : [],
                                  ),
                                  child: Text(size, style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: selectedSize == size ? FontWeight.bold : FontWeight.normal, color: selectedSize == size ? Colors.white : darkBrown)),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 25),
                        
                        // Color Selection
                        Text("SELECT COLOR", style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 0.5)),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [primaryGold, secondaryGold, darkBrown, const Color(0xFF0A2A4A), const Color(0xFF4A4A00)].map((color) {
                              return GestureDetector(
                                onTap: () => setState(() => selectedColor = color),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 15),
                                  width: isTablet ? 45 : 35,
                                  height: isTablet ? 45 : 35,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: selectedColor == color ? primaryGold : Colors.transparent, width: 3),
                                    boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 25),
                        
                        // Stock Status (if available)
                        if (widget.product.stock != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: _getStockStatusColor(widget.product).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  (widget.product.stock ?? 0) > 0 ? Icons.check_circle : Icons.cancel,
                                  color: _getStockStatusColor(widget.product),
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _getStockStatusText(widget.product),
                                  style: TextStyle(
                                    color: _getStockStatusColor(widget.product),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
                        // Quantity
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("QUANTITY", style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 0.5)),
                            Container(
                              decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(15)),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.remove, color: primaryGold),
                                    onPressed: () {
                                      if (quantity > 1) {
                                        setState(() => quantity--);
                                      }
                                    },
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 15),
                                    child: Text(quantity.toString(), style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.bold, color: darkBrown)),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.add, color: primaryGold),
                                    onPressed: () {
                                      setState(() => quantity++);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        
                        // Customer Reviews Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("CUSTOMER REVIEWS", style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 0.5)),
                            ElevatedButton.icon(
                              onPressed: _showAddReviewDialog,
                              icon: Icon(Icons.rate_review, size: 16, color: primaryGold),
                              label: Text("Write Review", style: TextStyle(color: primaryGold)),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, elevation: 0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        reviews.isEmpty
                            ? Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: cream,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Center(
                                  child: Text(
                                    "No reviews yet. Be the first to review!",
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: reviews.length,
                                itemBuilder: (context, index) {
                                  return _buildReviewCard(reviews[index], isTablet);
                                },
                              ),
                        const SizedBox(height: 20),
                        
                        // DOUBLE LAYER BUTTONS
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: isTablet ? 55 : 50,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [primaryGold, secondaryGold]),
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                                ),
                                child: ElevatedButton(
                                  onPressed: addToCart,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.shopping_cart_outlined, size: isTablet ? 22 : 18, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Text(
                                        "ADD TO CART",
                                        style: TextStyle(fontSize: isTablet ? 14 : 12, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: isTablet ? 55 : 50,
                                decoration: BoxDecoration(
                                  color: darkBrown,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3))],
                                ),
                                child: ElevatedButton(
                                  onPressed: buyNow,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.flash_on, size: isTablet ? 22 : 18, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Text(
                                        "BUY NOW",
                                        style: TextStyle(fontSize: isTablet ? 14 : 12, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _showAddReviewDialog() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to write a review")),
      );
      return;
    }

    int rating = 5;
    TextEditingController commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Write a Review", style: TextStyle(color: darkBrown, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildStarIcon(1, rating, (newRating) => setDialogState(() => rating = newRating)),
                      _buildStarIcon(2, rating, (newRating) => setDialogState(() => rating = newRating)),
                      _buildStarIcon(3, rating, (newRating) => setDialogState(() => rating = newRating)),
                      _buildStarIcon(4, rating, (newRating) => setDialogState(() => rating = newRating)),
                      _buildStarIcon(5, rating, (newRating) => setDialogState(() => rating = newRating)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: commentController,
                    decoration: InputDecoration(
                      hintText: "Write your review...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (commentController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please enter your review")),
                      );
                      return;
                    }
                    Navigator.pop(context);
                    await _submitReview(rating, commentController.text);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
                  child: const Text("Submit"),
                ),
              ],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            );
          },
        );
      },
    );
  }

  Widget _buildStarIcon(int starNumber, int currentRating, Function(int) onTap) {
    return IconButton(
      icon: Icon(
        starNumber <= currentRating ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 32,
      ),
      onPressed: () => onTap(starNumber),
    );
  }

  Future<void> _submitReview(int rating, String comment) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('reviews').add({
        'productId': widget.product.id,
        'productName': widget.product.name,
        'userId': user.uid,
        'userName': user.displayName ?? user.email?.split('@').first ?? 'User',
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Thank you for your review!"), backgroundColor: Colors.green),
        );
        await _loadReviews();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit review. Please try again."), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildReviewCard(Map<String, dynamic> review, bool isTablet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(isTablet ? 15 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: primaryGold.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Profile Avatar
              Container(
                width: isTablet ? 50 : 45,
                height: isTablet ? 50 : 45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [primaryGold, secondaryGold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryGold.withOpacity(0.3),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    review['avatar'],
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review["name"],
                      style: TextStyle(
                        fontSize: isTablet ? 16 : 14,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        ...List.generate(5, (index) {
                          return Icon(
                            index < (review["rating"] as int) ? Icons.star : Icons.star_border,
                            size: isTablet ? 16 : 14,
                            color: Colors.amber,
                          );
                        }),
                        const SizedBox(width: 10),
                        Text(
                          review["date"],
                          style: TextStyle(
                            fontSize: isTablet ? 12 : 10,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              review["comment"],
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}