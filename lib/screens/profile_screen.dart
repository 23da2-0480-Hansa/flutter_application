import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'login_screen.dart';
import 'address_screen.dart';
import 'settings_screen.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // User data
  String userName = "";
  String userEmail = "";
  String userPhone = "";
  String userLocation = "";
  String userBio = "";
  String userId = "";
  
  // Profile image
  String? _selectedAvatarType;
  int? _selectedIndex;
  String? _profileImageUrl;
  
  // Edit mode
  bool isEditing = false;
  bool _isLoading = true;
  
  // Wishlist items from Firebase
  List<Map<String, dynamic>> wishlistItems = [];
  
  // Orders from Firebase
  List<Map<String, dynamic>> orders = [];
  
  // Reviews from Firebase
  List<Map<String, dynamic>> reviews = [];
  
  // Coupons
  List<Map<String, dynamic>> coupons = [];
  
  // Controllers for editing
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController bioController = TextEditingController();

  // Review edit controllers
  final TextEditingController editReviewController = TextEditingController();
  double editRating = 5;
  String? editingReviewId;
  String? editingProductId;
  String? editingProductName;

  // Add review controllers
  final TextEditingController addReviewController = TextEditingController();
  double addRating = 5;
  String? selectedProductId;
  String? selectedProductName;
  String selectedCategory = 'All';

  // Categories list
  final List<String> categories = ['All', 'Leather Bags', 'Kids Items', 'Sarees', 'Lehengas', 'Kurtis', 'Gowns', 'Suits', 'Blouses'];

  // Luxury color scheme
  final Color primaryGold = const Color(0xFFB69B7C);
  final Color secondaryGold = const Color(0xFFD4B595);
  final Color darkBrown = const Color(0xFF2C1810);
  final Color lightBg = const Color(0xFFFAF6F1);
  final Color cream = const Color(0xFFF5E6D3);

  // Avatar colors list
  final List<Color> avatarColors = [
    const Color(0xFFB69B7C),
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.pink,
  ];

  // Avatar icons list
  final List<IconData> avatarIcons = [
    Icons.person,
    Icons.face,
    Icons.face_2,
    Icons.face_3,
    Icons.face_4,
    Icons.face_5,
    Icons.face_6,
    Icons.emoji_emotions,
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadWishlist();
    _loadOrders();
    _loadReviews();
    _loadCoupons();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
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
            _selectedAvatarType = data['avatarType'];
            _selectedIndex = data['avatarIndex'];
            _profileImageUrl = data['profileImageUrl'];
          });
        }
      }
    } catch (e) {
      print('Error loading profile image: $e');
    }
  }

  Future<void> _saveProfileImage() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'avatarType': _selectedAvatarType,
          'avatarIndex': _selectedIndex,
          'profileImageUrl': _profileImageUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error saving profile image: $e');
    }
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        userId = user.uid;
        userEmail = user.email ?? "";
        userName = user.displayName ?? user.email?.split('@').first ?? "User";
        
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        
        if (userDoc.exists) {
          var data = userDoc.data() as Map<String, dynamic>;
          userPhone = data['phone'] ?? "";
          userLocation = data['address'] ?? "";
          userBio = data['bio'] ?? "Fashion enthusiast | Luxury lover";
          _selectedAvatarType = data['avatarType'];
          _selectedIndex = data['avatarIndex'];
        } else {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'name': userName,
            'email': userEmail,
            'phone': '',
            'address': '',
            'bio': 'Fashion enthusiast | Luxury lover',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        
        nameController.text = userName;
        emailController.text = userEmail;
        phoneController.text = userPhone;
        locationController.text = userLocation;
        bioController.text = userBio;
      }
    } catch (e) {
      print('Error loading user data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadWishlist() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final wishlistDoc = await FirebaseFirestore.instance
            .collection('wishlist')
            .doc(user.uid)
            .get();
        
        if (wishlistDoc.exists) {
          var data = wishlistDoc.data() as Map<String, dynamic>;
          setState(() {
            wishlistItems = List<Map<String, dynamic>>.from(data['items'] ?? []);
          });
        }
      }
    } catch (e) {
      print('Error loading wishlist: $e');
    }
  }

  Future<void> _loadOrders() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final ordersSnapshot = await FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .orderBy('orderDate', descending: true)
            .get();
        
        setState(() {
          orders = ordersSnapshot.docs.map((doc) {
            var data = doc.data() as Map<String, dynamic>;
            return {
              'id': doc.id,
              'orderId': data['orderId'] ?? doc.id.substring(0, 8),
              'date': data['orderDate'] != null 
                  ? (data['orderDate'] as Timestamp).toDate().toString().split(' ')[0]
                  : DateTime.now().toString().split(' ')[0],
              'total': data['totalAmount'] ?? 0,
              'status': data['status'] ?? 'pending',
              'items': data['itemCount'] ?? data['items']?.length ?? 0,
            };
          }).toList();
        });
      }
    } catch (e) {
      print('Error loading orders: $e');
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
            'status': newStatus,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      
      await _loadOrders();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Order status updated to $newStatus!"),
            backgroundColor: newStatus == 'delivered' ? Colors.green : primaryGold,
          ),
        );
      }
    } catch (e) {
      print('Error updating order status: $e');
    }
  }

  Future<void> _deleteOrder(String orderId) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Delete Order", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: Text("Are you sure you want to delete this order?", style: TextStyle(color: Colors.grey.shade600)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
          ],
        );
      },
    );
    
    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('orders').doc(orderId).delete();
        await _loadOrders();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Order deleted!"), backgroundColor: Colors.green));
        }
      } catch (e) {
        print('Error deleting order: $e');
      }
    }
  }

  // ==================== REVIEW METHODS WITH FIREBASE ====================
  
  Future<void> _loadReviews() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final reviewsSnapshot = await FirebaseFirestore.instance
            .collection('reviews')
            .where('userId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .get();
        
        setState(() {
          reviews = reviewsSnapshot.docs.map((doc) {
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
        });
      }
    } catch (e) {
      print('Error loading reviews: $e');
    }
  }

  Future<void> _addReviewToFirebase() async {
    // FIXED: Better validation with error messages
    if (selectedProductId == null || selectedProductId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a product from the list below"), backgroundColor: Colors.red),
      );
      return;
    }
    
    if (selectedProductName == null || selectedProductName!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a valid product"), backgroundColor: Colors.red),
      );
      return;
    }
    
    if (addReviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please write your review"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final reviewData = {
          'userId': user.uid,
          'userName': userName,
          'userEmail': user.email,
          'productId': selectedProductId,
          'productName': selectedProductName,
          'rating': addRating,
          'comment': addReviewController.text.trim(),
          'review': addReviewController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        
        // Add to Firestore
        await FirebaseFirestore.instance.collection('reviews').add(reviewData);
        
        // Update product rating
        await _updateProductRating(selectedProductId!);
        
        // Clear form
        addReviewController.clear();
        addRating = 5;
        selectedProductId = null;
        selectedProductName = null;
        
        // Reload reviews
        await _loadReviews();
        
        if (mounted) {
          Navigator.pop(context); // Close bottom sheet
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Review added successfully to Firestore!"), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      print('Error adding review: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to add review: ${e.toString()}"), backgroundColor: Colors.red),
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

  Future<void> _updateProductRating(String productId) async {
    try {
      final reviewsSnapshot = await FirebaseFirestore.instance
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
      
      await FirebaseFirestore.instance.collection('products').doc(productId).update({
        'averageRating': averageRating,
        'reviewCount': reviewCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating product rating: $e');
    }
  }

  Future<void> _updateReviewInFirebase() async {
    if (editReviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please write a review"), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('reviews').doc(editingReviewId).update({
        'rating': editRating,
        'comment': editReviewController.text.trim(),
        'review': editReviewController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      if (editingProductId != null) {
        await _updateProductRating(editingProductId!);
      }
      
      await _loadReviews();
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Review updated successfully!"), backgroundColor: Color(0xFFB69B7C)),
        );
      }
    } catch (e) {
      print('Error updating review: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update review"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _deleteReviewFromFirebase(String reviewId) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Delete Review", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: Text("Are you sure you want to delete this review? This action cannot be undone.", style: TextStyle(color: Colors.grey.shade600)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
          ],
        );
      },
    );
    
    if (confirm == true) {
      try {
        // Get productId before deleting
        final reviewDoc = await FirebaseFirestore.instance.collection('reviews').doc(reviewId).get();
        String? productId;
        if (reviewDoc.exists) {
          var data = reviewDoc.data() as Map<String, dynamic>;
          productId = data['productId'];
        }
        
        await FirebaseFirestore.instance.collection('reviews').doc(reviewId).delete();
        
        if (productId != null) {
          await _updateProductRating(productId);
        }
        
        await _loadReviews();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Review deleted from database!"), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        print('Error deleting review: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to delete review"), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _showAddReviewBottomSheet() {
    addReviewController.clear();
    addRating = 5;
    selectedProductId = null;
    selectedProductName = null;
    selectedCategory = 'All';
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: lightBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                            color: primaryGold.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text("Add New Review", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkBrown)),
                        const SizedBox(height: 5),
                        Text("Share your experience", style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  
                  // Category Filter
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected = selectedCategory == category;
                        return GestureDetector(
                          onTap: () {
                            setSheetState(() {
                              selectedCategory = category;
                              selectedProductId = null;
                              selectedProductName = null;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? primaryGold : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: primaryGold.withOpacity(0.3)),
                            ),
                            child: Text(
                              category,
                              style: TextStyle(
                                color: isSelected ? Colors.white : darkBrown,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Product Selection by Category - FIXED
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('products')
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return Container(
                                  padding: const EdgeInsets.all(20),
                                  child: const Center(child: CircularProgressIndicator()),
                                );
                              }
                              
                              // Filter products by selected category
                              List<QueryDocumentSnapshot> products = snapshot.data!.docs;
                              if (selectedCategory != 'All') {
                                products = products.where((doc) {
                                  var data = doc.data() as Map<String, dynamic>;
                                  return data['category'] == selectedCategory;
                                }).toList();
                              }
                              
                              if (products.isEmpty) {
                                return Container(
                                  padding: const EdgeInsets.all(40),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(Icons.inventory_2, size: 50, color: Colors.grey.shade300),
                                      const SizedBox(height: 10),
                                      Text("No products in $selectedCategory", style: TextStyle(color: Colors.grey.shade600)),
                                      const SizedBox(height: 5),
                                      Text("Please select a different category", style: TextStyle(fontSize: 12, color: primaryGold)),
                                    ],
                                  ),
                                );
                              }
                              
                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: cream),
                                ),
                                child: Column(
                                  children: [
                                    // Show selected product
                                    if (selectedProductId != null && selectedProductName != null)
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: primaryGold.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: primaryGold),
                                        ),
                                        margin: const EdgeInsets.all(8),
                                        child: Row(
                                          children: [
                                            Icon(Icons.check_circle, color: primaryGold, size: 20),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    "Selected Product:",
                                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                  ),
                                                  Text(
                                                    selectedProductName ?? '',
                                                    style: TextStyle(fontWeight: FontWeight.w600, color: primaryGold),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.close, size: 18, color: Colors.grey),
                                              onPressed: () {
                                                setSheetState(() {
                                                  selectedProductId = null;
                                                  selectedProductName = null;
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    
                                    // Product Grid
                                    GridView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 0.8,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 12,
                                      ),
                                      itemCount: products.length,
                                      itemBuilder: (context, index) {
                                        var data = products[index].data() as Map<String, dynamic>;
                                        final productId = products[index].id;
                                        final productName = data['name'] ?? 'Product';
                                        final productImage = data['imageUrl'] ?? '';
                                        final isSelected = selectedProductId == productId;
                                        
                                        return GestureDetector(
                                          onTap: () {
                                            setSheetState(() {
                                              selectedProductId = productId;
                                              selectedProductName = productName;
                                            });
                                            // Show confirmation
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text("Selected: $productName"),
                                                backgroundColor: primaryGold,
                                                duration: const Duration(seconds: 1),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: isSelected ? primaryGold.withOpacity(0.1) : Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: isSelected ? primaryGold : cream,
                                                width: isSelected ? 2 : 1,
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                ClipRRect(
                                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                                  child: productImage.startsWith('http')
                                                      ? Image.network(
                                                          productImage,
                                                          height: 100,
                                                          width: double.infinity,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (context, error, stackTrace) {
                                                            return Container(
                                                              height: 100,
                                                              color: cream,
                                                              child: Icon(Icons.image_not_supported, color: primaryGold),
                                                            );
                                                          },
                                                        )
                                                      : Container(
                                                          height: 100,
                                                          color: cream,
                                                          child: Icon(Icons.image, color: primaryGold),
                                                        ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.all(8),
                                                  child: Text(
                                                    productName,
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                                      color: darkBrown,
                                                    ),
                                                  ),
                                                ),
                                                if (isSelected)
                                                  Padding(
                                                    padding: const EdgeInsets.only(left: 8, bottom: 8),
                                                    child: Icon(Icons.check_circle, color: primaryGold, size: 16),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          
                          // Rating Stars
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text("Your Rating", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: darkBrown)),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    return IconButton(
                                      icon: Icon(
                                        index < addRating ? Icons.star : Icons.star_border,
                                        color: Colors.amber,
                                        size: 40,
                                      ),
                                      onPressed: () {
                                        setSheetState(() {
                                          addRating = index + 1;
                                        });
                                      },
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Review Text
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text("Your Review", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: darkBrown)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: addReviewController,
                                  maxLines: 5,
                                  decoration: InputDecoration(
                                    hintText: "Write your experience with this product...",
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    filled: true,
                                    fillColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Submit Button
                          ElevatedButton(
                            onPressed: () {
                              // Debug print to check values
                              print("Selected Product ID: $selectedProductId");
                              print("Selected Product Name: $selectedProductName");
                              print("Review Text: ${addReviewController.text}");
                              print("Rating: $addRating");
                              
                              if (selectedProductId == null || selectedProductId!.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("⚠️ Please tap on a product to select it first!"),
                                    backgroundColor: Colors.orange,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                                return;
                              }
                              
                              _addReviewToFirebase();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGold,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: const Text("Submit Review", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(height: 10),
                          if (selectedProductId == null)
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                "⚠️ Tap on any product above to select it",
                                style: TextStyle(fontSize: 12, color: Colors.orange.shade700),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditReviewDialog(Map<String, dynamic> review) {
    editingReviewId = review['id'];
    editingProductId = review['productId'];
    editingProductName = review['product'];
    editReviewController.text = review['review'];
    editRating = (review['rating'] ?? 5).toDouble();
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Edit Review", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cream,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shopping_bag, color: primaryGold, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            editingProductName ?? '',
                            style: TextStyle(fontWeight: FontWeight.w500, color: darkBrown),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < editRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 36,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            editRating = index + 1;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: editReviewController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: "Your Review",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: _updateReviewInFirebase,
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
                  child: const Text("Update Review"),
                ),
              ],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            );
          },
        );
      },
    );
  }

  Future<void> _loadCoupons() async {
    try {
      final couponsSnapshot = await FirebaseFirestore.instance
          .collection('coupons')
          .get();
      
      setState(() {
        if (couponsSnapshot.docs.isNotEmpty) {
          coupons = couponsSnapshot.docs.map((doc) {
            var data = doc.data() as Map<String, dynamic>;
            return {
              'code': data['code'] ?? '',
              'discount': data['discount'] ?? '',
              'valid': data['valid'] ?? '',
              'min': data['min'] ?? '',
              'bgColor': data['bgColor'] != null 
                  ? Color(int.parse(data['bgColor']))
                  : primaryGold,
            };
          }).toList();
        } else {
          coupons = [
            {"code": "LUXURY20", "discount": "20% OFF", "valid": "Valid until Dec 31, 2026", "min": "Min purchase \$100", "bgColor": primaryGold},
            {"code": "GOLD10", "discount": "\$10 OFF", "valid": "Valid until Dec 31, 2026", "min": "Min purchase \$50", "bgColor": Colors.blue},
            {"code": "FREESHIP", "discount": "Free Shipping", "valid": "Valid until Dec 31, 2026", "min": "Min purchase \$75", "bgColor": Colors.green},
          ];
        }
      });
    } catch (e) {
      print('Error loading coupons: $e');
      setState(() {
        coupons = [
          {"code": "LUXURY20", "discount": "20% OFF", "valid": "Valid until Dec 31, 2026", "min": "Min purchase \$100", "bgColor": primaryGold},
          {"code": "GOLD10", "discount": "\$10 OFF", "valid": "Valid until Dec 31, 2026", "min": "Min purchase \$50", "bgColor": Colors.blue},
          {"code": "FREESHIP", "discount": "Free Shipping", "valid": "Valid until Dec 31, 2026", "min": "Min purchase \$75", "bgColor": Colors.green},
        ];
      });
    }
  }

  Future<void> _saveProfile() async {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your name"), backgroundColor: Colors.red),
      );
      return;
    }
    
    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User not logged in");
      
      await user.updateDisplayName(nameController.text.trim());
      await user.reload();
      
      final userData = {
        'name': nameController.text.trim(),
        'email': user.email ?? '',
        'phone': phoneController.text.trim(),
        'address': locationController.text.trim(),
        'bio': bioController.text.trim(),
        'avatarType': _selectedAvatarType,
        'avatarIndex': _selectedIndex,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(userData, SetOptions(merge: true));
      
      setState(() {
        userName = nameController.text.trim();
        userPhone = phoneController.text.trim();
        userLocation = locationController.text.trim();
        userBio = bioController.text.trim();
        isEditing = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully!"), backgroundColor: Color(0xFFB69B7C)),
        );
      }
    } catch (e) {
      print('Error saving profile: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addNewCoupon(Map<String, dynamic> couponData) async {
    try {
      await FirebaseFirestore.instance.collection('coupons').add({
        'code': couponData['code'],
        'discount': couponData['discount'],
        'valid': couponData['valid'],
        'min': couponData['min'],
        'bgColor': couponData['bgColor'].toString(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _loadCoupons();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Coupon added successfully!"), backgroundColor: Color(0xFFB69B7C)),
      );
    } catch (e) {
      print('Error adding coupon: $e');
    }
  }

  Future<void> _removeFromWishlist(String productId) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        wishlistItems.removeWhere((item) => item['productId'] == productId);
        await FirebaseFirestore.instance.collection('wishlist').doc(user.uid).update({
          'items': wishlistItems,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Removed from wishlist"), backgroundColor: Color(0xFFB69B7C)),
        );
      }
    } catch (e) {
      print('Error removing from wishlist: $e');
    }
  }

  Future<void> _logout() async {
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      print('Error logging out: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Profile Picture", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.color_lens, color: primaryGold),
                title: Text("Choose Avatar Color", style: TextStyle(color: darkBrown)),
                onTap: () {
                  Navigator.pop(context);
                  _showColorPickerDialog();
                },
              ),
              ListTile(
                leading: Icon(Icons.emoji_emotions, color: primaryGold),
                title: Text("Choose Default Avatar", style: TextStyle(color: darkBrown)),
                onTap: () {
                  Navigator.pop(context);
                  _showAvatarPickerDialog();
                },
              ),
            ],
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  void _showColorPickerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Choose Avatar Color", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: 300,
            height: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1,
              ),
              itemCount: avatarColors.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () async {
                    setState(() {
                      _selectedAvatarType = "color";
                      _selectedIndex = index;
                    });
                    await _saveProfileImage();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Avatar updated and saved!"), backgroundColor: Color(0xFFB69B7C)),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: avatarColors[index],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                    ),
                    child: const Center(child: Icon(Icons.person, color: Colors.white, size: 35)),
                  ),
                );
              },
            ),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  void _showAvatarPickerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Choose Avatar", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: 300,
            height: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1,
              ),
              itemCount: avatarIcons.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () async {
                    setState(() {
                      _selectedAvatarType = "avatar";
                      _selectedIndex = index;
                    });
                    await _saveProfileImage();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Avatar updated and saved!"), backgroundColor: Color(0xFFB69B7C)),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryGold, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                    ),
                    child: Center(child: Icon(avatarIcons[index], color: primaryGold, size: 40)),
                  ),
                );
              },
            ),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  Widget _buildProfileAvatar(bool isTablet) {
    if (_selectedAvatarType == "color" && _selectedIndex != null) {
      return CircleAvatar(
        radius: isTablet ? 60 : 50,
        backgroundColor: avatarColors[_selectedIndex! % avatarColors.length],
        child: Icon(Icons.person, size: isTablet ? 50 : 40, color: Colors.white),
      );
    } else if (_selectedAvatarType == "avatar" && _selectedIndex != null) {
      return CircleAvatar(
        radius: isTablet ? 60 : 50,
        backgroundColor: cream,
        child: Icon(avatarIcons[_selectedIndex! % avatarIcons.length], size: isTablet ? 50 : 40, color: primaryGold),
      );
    } else {
      return CircleAvatar(
        radius: isTablet ? 60 : 50,
        backgroundColor: cream,
        child: Icon(Icons.person_outline, size: isTablet ? 50 : 40, color: primaryGold),
      );
    }
  }

  void _showAddCouponDialog() {
    TextEditingController codeController = TextEditingController();
    TextEditingController discountController = TextEditingController();
    TextEditingController validController = TextEditingController();
    TextEditingController minController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add New Coupon", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeController, decoration: InputDecoration(labelText: "Coupon Code", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: discountController, decoration: InputDecoration(labelText: "Discount", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: validController, decoration: InputDecoration(labelText: "Valid Until", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: minController, decoration: InputDecoration(labelText: "Minimum Purchase", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                if (codeController.text.isNotEmpty) {
                  _addNewCoupon({
                    'code': codeController.text.toUpperCase(),
                    'discount': discountController.text,
                    'valid': "Valid until ${validController.text}",
                    'min': "Min purchase ${minController.text}",
                    'bgColor': primaryGold,
                  });
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
              child: const Text("Add Coupon"),
            ),
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  void _showCouponsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(color: lightBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
              child: Column(
                children: [
                  Container(padding: const EdgeInsets.all(16), child: Column(children: [Container(width: 50, height: 5, decoration: BoxDecoration(color: primaryGold.withOpacity(0.3), borderRadius: BorderRadius.circular(10))), const SizedBox(height: 15), Text("My Coupons", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkBrown)), const SizedBox(height: 5), Text("You have ${coupons.length} active coupons", style: TextStyle(fontSize: 14, color: Colors.grey.shade600))])),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: coupons.length,
                      itemBuilder: (context, index) {
                        final coupon = coupons[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(gradient: LinearGradient(colors: [(coupon["bgColor"] as Color).withOpacity(0.8), coupon["bgColor"] as Color]), borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15))),
                                child: Row(
                                  children: [
                                    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.local_offer, color: coupon["bgColor"] as Color, size: 24)),
                                    const SizedBox(width: 15),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(coupon["discount"], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)), const SizedBox(height: 4), Text(coupon["code"], style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.9)))])),
                                    GestureDetector(
                                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Copied: ${coupon["code"]}"), backgroundColor: primaryGold)),
                                      child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text("COPY", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: coupon["bgColor"] as Color))),
                                    ),
                                  ],
                                ),
                              ),
                              Container(padding: const EdgeInsets.all(12), child: Row(children: [Icon(Icons.timer_outlined, color: Colors.grey.shade500, size: 14), const SizedBox(width: 5), Text(coupon["valid"], style: TextStyle(fontSize: 12, color: Colors.grey.shade600)), const Spacer(), Icon(Icons.attach_money, color: Colors.grey.shade500, size: 14), const SizedBox(width: 5), Text(coupon["min"], style: TextStyle(fontSize: 12, color: Colors.grey.shade600))])),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(padding: const EdgeInsets.all(16), child: ElevatedButton.icon(onPressed: () { Navigator.pop(context); _showAddCouponDialog(); }, icon: const Icon(Icons.add), label: const Text("Add New Coupon"), style: ElevatedButton.styleFrom(backgroundColor: primaryGold, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showOrdersBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(color: lightBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
              child: Column(
                children: [
                  Container(padding: const EdgeInsets.all(16), child: Column(children: [Container(width: 50, height: 5, decoration: BoxDecoration(color: primaryGold.withOpacity(0.3), borderRadius: BorderRadius.circular(10))), const SizedBox(height: 15), Text("My Orders", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkBrown)), const SizedBox(height: 5), Text("You have ${orders.length} orders", style: TextStyle(fontSize: 14, color: Colors.grey.shade600))])),
                  Expanded(
                    child: orders.isEmpty
                        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.shopping_bag_outlined, size: 60, color: Colors.grey.shade300), const SizedBox(height: 16), Text("No orders yet", style: TextStyle(color: Colors.grey.shade600))]))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: orders.length,
                            itemBuilder: (context, index) {
                              final order = orders[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.shopping_bag_outlined, color: primaryGold, size: 24)),
                                        const SizedBox(width: 15),
                                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("#${order['orderId']}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: darkBrown)), Text("Date: ${order['date']}", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)), Text("Items: ${order['items']}", style: TextStyle(fontSize: 12, color: Colors.grey.shade600))])),
                                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text("\$${order['total']?.toStringAsFixed(2) ?? '0.00'}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryGold)), GestureDetector(onTap: () { String newStatus = order['status'] == 'pending' ? 'delivered' : 'pending'; _updateOrderStatus(order['id'], newStatus); setSheetState(() {}); }, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: order['status'] == 'delivered' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Text(order['status'] ?? 'pending', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: order['status'] == 'delivered' ? Colors.green : Colors.orange))))]),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(mainAxisAlignment: MainAxisAlignment.end, children: [IconButton(icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 28), onPressed: () async { await _deleteOrder(order['id']); setSheetState(() {}); }), if (order['status'] == 'pending') const SizedBox(width: 10), if (order['status'] == 'pending') IconButton(icon: Icon(Icons.local_shipping, color: primaryGold, size: 28), onPressed: () async { await _updateOrderStatus(order['id'], 'delivered'); setSheetState(() {}); })]),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showWishlistBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(color: lightBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
              child: Column(
                children: [
                  Container(padding: const EdgeInsets.all(16), child: Column(children: [Container(width: 50, height: 5, decoration: BoxDecoration(color: primaryGold.withOpacity(0.3), borderRadius: BorderRadius.circular(10))), const SizedBox(height: 15), Text("My Wishlist", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkBrown)), const SizedBox(height: 5), Text("You have ${wishlistItems.length} items", style: TextStyle(fontSize: 14, color: Colors.grey.shade600))])),
                  Expanded(
                    child: wishlistItems.isEmpty
                        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.favorite_border, size: 60, color: Colors.grey.shade300), const SizedBox(height: 16), Text("No items in wishlist", style: TextStyle(color: Colors.grey.shade600))]))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: wishlistItems.length,
                            itemBuilder: (context, index) {
                              final item = wishlistItems[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]),
                                child: Row(
                                  children: [
                                    ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(item['imageUrl'] ?? '', width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Container(width: 60, height: 60, color: cream, child: const Icon(Icons.image_not_supported)))),
                                    const SizedBox(width: 15),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item['name'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkBrown)), Text("\$${item['price']?.toStringAsFixed(2) ?? '0.00'}", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryGold))])),
                                    IconButton(icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 28), onPressed: () { setSheetState(() { wishlistItems.removeAt(index); }); _removeFromWishlist(item['productId']); }),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showReviewsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(color: lightBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(width: 50, height: 5, decoration: BoxDecoration(color: primaryGold.withOpacity(0.3), borderRadius: BorderRadius.circular(10))),
                        const SizedBox(height: 15),
                        Text("My Reviews", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkBrown)),
                        const SizedBox(height: 5),
                        Text("You have written ${reviews.length} reviews", style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showAddReviewBottomSheet();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text("Write a New Review"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGold,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        minimumSize: const Size(double.infinity, 45),
                      ),
                    ),
                  ),
                  Expanded(
                    child: reviews.isEmpty
                        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.star_outline, size: 60, color: Colors.grey.shade300), const SizedBox(height: 16), Text("No reviews yet", style: TextStyle(color: Colors.grey.shade600)), const SizedBox(height: 8), Text("Tap + to write your first review", style: TextStyle(fontSize: 12, color: primaryGold))]))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: reviews.length,
                            itemBuilder: (context, index) {
                              final review = reviews[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.star, color: primaryGold, size: 24)),
                                        const SizedBox(width: 15),
                                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(review['product'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkBrown)), Row(children: List.generate(5, (starIndex) => Icon(starIndex < (review['rating'] ?? 0) ? Icons.star : Icons.star_border, size: 16, color: Colors.amber)))])),
                                        Text(review['date'], style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(review['review'], style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.edit, color: primaryGold, size: 24),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _showEditReviewDialog(review);
                                          },
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 24),
                                          onPressed: () async {
                                            await _deleteReviewFromFirebase(review['id']);
                                            setSheetState(() {});
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showHelpSupportBottomSheet() {
    List<Map<String, dynamic>> faqs = [
      {"question": "How to track my order?", "answer": "Go to My Orders section and click on your order to see tracking details."},
      {"question": "What is return policy?", "answer": "30 days return policy with original packaging and tags."},
      {"question": "How to apply coupon?", "answer": "Enter coupon code at checkout page before payment."},
      {"question": "Shipping time?", "answer": "Standard shipping takes 3-5 business days."},
      {"question": "Payment methods?", "answer": "Credit Card, Debit Card, Cash on Delivery available."},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(color: lightBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
          child: Column(
            children: [
              Container(padding: const EdgeInsets.all(16), child: Column(children: [Container(width: 50, height: 5, decoration: BoxDecoration(color: primaryGold.withOpacity(0.3), borderRadius: BorderRadius.circular(10))), const SizedBox(height: 15), Text("Help & Support", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkBrown)), const SizedBox(height: 5), Text("We're here to help you 24/7", style: TextStyle(fontSize: 14, color: Colors.grey.shade600))])),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]),
                      child: Column(
                        children: [
                          Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.phone_in_talk, color: primaryGold, size: 24)), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Call Us", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkBrown)), Text("+94 74 155 4451", style: TextStyle(fontSize: 14, color: primaryGold)), Text("Mon-Sat, 9AM - 8PM", style: TextStyle(fontSize: 12, color: Colors.grey.shade600))]))]),
                          Divider(height: 20, color: cream),
                          Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.email_outlined, color: primaryGold, size: 24)), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Email Us", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkBrown)), Text("support@royalmart.com", style: TextStyle(fontSize: 14, color: primaryGold)), Text("Response within 24 hours", style: TextStyle(fontSize: 12, color: Colors.grey.shade600))]))]),
                          Divider(height: 20, color: cream),
                          Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.chat_bubble_outline, color: primaryGold, size: 24)), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Live Chat", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkBrown)), Text("Chat with our support team", style: TextStyle(fontSize: 14, color: primaryGold)), Text("Available 24/7", style: TextStyle(fontSize: 12, color: Colors.grey.shade600))]))]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(Icons.quiz, color: primaryGold, size: 22), const SizedBox(width: 10), Text("Frequently Asked Questions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkBrown))]), const SizedBox(height: 15), ...faqs.map((faq) => _buildFaqItem(faq["question"], faq["answer"]))]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return ExpansionTile(
      title: Text(question, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: darkBrown)),
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      collapsedShape: const Border(),
      shape: const Border(),
      children: [Padding(padding: const EdgeInsets.all(16), child: Text(answer, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.5)))],
    );
  }

  void _cancelEdit() {
    setState(() {
      nameController.text = userName;
      emailController.text = userEmail;
      phoneController.text = userPhone;
      locationController.text = userLocation;
      bioController.text = userBio;
      isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: lightBg,
        body: const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB69B7C)))),
      );
    }

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        title: isEditing 
          ? Text("EDIT PROFILE", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600, letterSpacing: 1.5))
          : Row(mainAxisAlignment: MainAxisAlignment.center, children: [Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(gradient: LinearGradient(colors: [primaryGold, secondaryGold]), shape: BoxShape.circle, boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.3), blurRadius: 6)]), child: const Icon(Icons.workspace_premium, size: 20, color: Colors.white)), const SizedBox(width: 8), ShaderMask(shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFFD4B595), Color(0xFFB69B7C), Color(0xFF8B6914)], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(bounds), child: const Text("ROYAL MART", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)))]),
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: darkBrown), onPressed: () { if (isEditing) { _cancelEdit(); } else { Navigator.pop(context); } }),
        actions: [if (!isEditing) IconButton(icon: Icon(Icons.edit, color: primaryGold), onPressed: () => setState(() => isEditing = true))],
      ),
      body: isEditing ? _buildEditMode(isTablet) : _buildViewMode(isTablet),
    );
  }

  Widget _buildViewMode(bool isTablet) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(top: isTablet ? 40 : 30, bottom: isTablet ? 30 : 20),
            width: double.infinity,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [primaryGold, secondaryGold]), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.3), blurRadius: 20)]),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _showImagePickerDialog,
                  child: Stack(children: [Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: darkBrown.withOpacity(0.2), blurRadius: 10)]), child: _buildProfileAvatar(isTablet)), Positioned(bottom: 5, right: 5, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(Icons.camera_alt, size: isTablet ? 20 : 16, color: primaryGold)))]),
                ),
                const SizedBox(height: 16),
                Text(userName, style: TextStyle(fontSize: isTablet ? 28 : 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 5),
                Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: Text(userEmail, style: TextStyle(fontSize: isTablet ? 16 : 14, color: Colors.white))),
                const SizedBox(height: 10),
                Text(userBio, style: TextStyle(fontSize: isTablet ? 14 : 12, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 16),
            child: Row(
              children: [
                Expanded(child: GestureDetector(onTap: _showOrdersBottomSheet, child: Container(padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]), child: Column(children: [Icon(Icons.shopping_bag_outlined, color: primaryGold, size: isTablet ? 24 : 20), const SizedBox(height: 6), Text("${orders.length}", style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.bold, color: darkBrown)), Text("Orders", style: TextStyle(fontSize: isTablet ? 12 : 11, color: Colors.grey.shade600))])))),
                const SizedBox(width: 10),
                Expanded(child: GestureDetector(onTap: _showWishlistBottomSheet, child: Container(padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]), child: Column(children: [Icon(Icons.favorite_outline, color: primaryGold, size: isTablet ? 24 : 20), const SizedBox(height: 6), Text("${wishlistItems.length}", style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.bold, color: darkBrown)), Text("Wishlist", style: TextStyle(fontSize: isTablet ? 12 : 11, color: Colors.grey.shade600))])))),
                const SizedBox(width: 10),
                Expanded(child: GestureDetector(onTap: _showReviewsBottomSheet, child: Container(padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]), child: Column(children: [Icon(Icons.star_outline, color: primaryGold, size: isTablet ? 24 : 20), const SizedBox(height: 6), Text("${reviews.length}", style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.bold, color: darkBrown)), Text("Reviews", style: TextStyle(fontSize: isTablet ? 12 : 11, color: Colors.grey.shade600))])))),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 16),
            child: Column(
              children: [
                _buildMenuItem(Icons.location_on_outlined, "Address Book", () { Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressScreen())); }),
                const SizedBox(height: 12),
                _buildMenuItem(Icons.settings_outlined, "Settings", () { Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())); }),
                const SizedBox(height: 12),
                _buildMenuItem(Icons.card_giftcard_outlined, "Coupons", _showCouponsBottomSheet),
                const SizedBox(height: 12),
                _buildMenuItem(Icons.help_outline, "Help & Support", _showHelpSupportBottomSheet),
                const SizedBox(height: 20),
                Divider(color: cream, height: 1),
                const SizedBox(height: 20),
                _buildMenuItem(Icons.logout_outlined, "Logout", _showLogoutDialog, isLogout: true),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {bool isLogout = false}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 5)]),
      child: ListTile(
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: primaryGold, size: 20)),
        title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: isLogout ? primaryGold : darkBrown)),
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: primaryGold),
        onTap: onTap,
      ),
    );
  }

  Widget _buildEditMode(bool isTablet) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isTablet ? 24 : 16),
      child: Column(
        children: [
          GestureDetector(
            onTap: _showImagePickerDialog,
            child: Stack(children: [Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.3), blurRadius: 20)]), child: _buildProfileAvatar(isTablet)), Positioned(bottom: 5, right: 5, child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: primaryGold, shape: BoxShape.circle), child: Icon(Icons.camera_alt, size: isTablet ? 20 : 16, color: Colors.white)))]),
          ),
          const SizedBox(height: 20),
          Text("Tap to change profile picture", style: TextStyle(fontSize: isTablet ? 14 : 12, color: primaryGold)),
          const SizedBox(height: 30),
          Container(
            padding: EdgeInsets.all(isTablet ? 24 : 20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.1), blurRadius: 10)]),
            child: Column(
              children: [
                _buildTextField(nameController, "Full Name", Icons.person_outline),
                const SizedBox(height: 16),
                _buildTextField(emailController, "Email Address", Icons.email_outlined),
                const SizedBox(height: 16),
                _buildTextField(phoneController, "Phone Number", Icons.phone_outlined),
                const SizedBox(height: 16),
                _buildTextField(locationController, "Location", Icons.location_on_outlined),
                const SizedBox(height: 16),
                _buildTextField(bioController, "Bio", Icons.info_outline, maxLines: 2),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: _cancelEdit, style: OutlinedButton.styleFrom(foregroundColor: Colors.grey.shade600, side: BorderSide(color: cream), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("CANCEL"))),
                    const SizedBox(width: 15),
                    Expanded(child: ElevatedButton(onPressed: _saveProfile, style: ElevatedButton.styleFrom(backgroundColor: primaryGold, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("SAVE"))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: darkBrown),
        prefixIcon: Icon(icon, color: primaryGold),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: cream)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryGold, width: 2)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Logout", style: TextStyle(color: darkBrown, fontWeight: FontWeight.w600)),
          content: Text("Are you sure you want to logout?", style: TextStyle(color: Colors.grey.shade600)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), style: TextButton.styleFrom(foregroundColor: Colors.grey.shade600), child: const Text("Cancel")),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: primaryGold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: _logout, child: const Text("Logout")),
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }
}