import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import 'product_list_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<Product> _allProducts = [];
  bool _isLoading = true;

  final List<Map<String, String>> categories = [
    {"name": "Men", "category": "Men", "icon": "man"},
    {"name": "Women", "category": "Women", "icon": "woman"},
    {"name": "Kids", "category": "Kids", "icon": "child_care"},
    {"name": "Accessories", "category": "Accessories", "icon": "watch"},
    {"name": "Home", "category": "Home", "icon": "home"},
    {"name": "Electronics", "category": "Electronics", "icon": "electrical_services"},
    {"name": "Sports", "category": "Sports", "icon": "sports_soccer"},
    {"name": "Beauty", "category": "Beauty", "icon": "spa"},
    {"name": "Books", "category": "Books", "icon": "book"},
    {"name": "Shoes", "category": "Shoes", "icon": "shopping_bag"},
    {"name": "Bags", "category": "Bags", "icon": "shopping_bag"},
    {"name": "Watches", "category": "Watches", "icon": "watch"},
    {"name": "Jewelry", "category": "Jewelry", "icon": "diamond"},
    {"name": "Perfumes", "category": "Perfumes", "icon": "spa"},
    {"name": "Toys", "category": "Toys", "icon": "toys"},
    {"name": "Furniture", "category": "Furniture", "icon": "chair"},
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('products')
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        List<Product> fetchedProducts = [];
        for (var doc in snapshot.docs) {
          var data = doc.data() as Map<String, dynamic>;
          fetchedProducts.add(Product(
            id: doc.id,
            name: data['name'] ?? '',
            price: (data['price'] ?? 0).toDouble(),
            image: data['imageUrl'] ?? '',
            category: data['category'] ?? 'All',
            description: data['description'] ?? '',
            originalPrice: data['originalPrice']?.toDouble(),
            discount: data['discount'],
          ));
        }
        setState(() {
          _allProducts = fetchedProducts;
        });
      } else {
        setState(() {
          _allProducts = getAllLocalProducts();
        });
      }
    } catch (e) {
      print('Error loading products: $e');
      setState(() {
        _allProducts = getAllLocalProducts();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Product> getAllLocalProducts() {
    return [
      Product(id: '1', name: "Leather Jacket", price: 59.99, image: "assets/images/jakets.jpg", category: "Men", description: "Stylish genuine leather jacket"),
      Product(id: '2', name: "Premium Boots", price: 69.99, image: "assets/images/boots.jpg", category: "Men", description: "High quality leather boots"),
      Product(id: '3', name: "Premium Hoodie", price: 39.99, image: "assets/images/hoodie.png", category: "Men", description: "Comfortable cotton hoodie"),
      Product(id: '4', name: "Designer Blazer", price: 79.99, image: "assets/images/blazer.png", category: "Men", description: "Elegant blazer for formal occasions"),
      Product(id: '5', name: "Silk Tie", price: 9.99, image: "assets/images/tie.jpg", category: "Men", description: "Premium silk tie"),
      Product(id: '6', name: "Leather Belt", price: 19.99, image: "assets/images/belt.jpeg", category: "Men", description: "Genuine leather belt"),
      Product(id: '7', name: "Designer Windbreaker", price: 49.99, image: "assets/images/Windbreaker.jpg", category: "Women", description: "Lightweight stylish windbreaker"),
      Product(id: '8', name: "Designer Heels", price: 189.99, image: "assets/images/DesignerHeels.jpg", category: "Women", description: "Elegant designer heels"),
      Product(id: '9', name: "Premium Skirt", price: 89.99, image: "assets/images/Premium Skirt.jpg", category: "Women", description: "Premium quality skirt"),
      Product(id: '10', name: "Luxury Handbag", price: 299.99, image: "assets/images/Luxury Handbag.jpg", category: "Women", description: "Luxury designer handbag"),
      Product(id: '11', name: "Kids Designer Dress", price: 49.99, image: "assets/images/Kids Designer Dress.jpg", category: "Kids", description: "Beautiful designer dress for kids"),
      Product(id: '12', name: "Kids Premium Jeans", price: 39.99, image: "assets/images/Kids Premium Jeans.jpg", category: "Kids", description: "Comfortable premium jeans"),
    ];
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case "man": return Icons.man;
      case "woman": return Icons.woman;
      case "child_care": return Icons.child_care;
      case "watch": return Icons.watch;
      case "home": return Icons.home;
      case "electrical_services": return Icons.electrical_services;
      case "sports_soccer": return Icons.sports_soccer;
      case "spa": return Icons.spa;
      case "book": return Icons.book;
      case "shopping_bag": return Icons.shopping_bag;
      case "diamond": return Icons.diamond;
      case "toys": return Icons.toys;
      case "chair": return Icons.chair;
      default: return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = screenWidth < 400 ? 2 : (screenWidth < 600 ? 3 : 4);
    double childAspectRatio = 0.85;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F1),
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFB69B7C).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shopping_bag_outlined, size: 22, color: Color(0xFFB69B7C)),
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFB69B7C), Color(0xFFD4B595)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: const Text("ROYAL MART", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2C1810)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB69B7C))))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                final item = categories[index];
                final iconData = _getIconData(item["icon"]!);
                
                return GestureDetector(
                  onTap: () {
                    List<Product> categoryProducts = _allProducts
                        .where((p) => p.category.toLowerCase() == item["category"]!.toLowerCase())
                        .toList();
                    
                    if (categoryProducts.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("No products found in ${item['name']} category"), backgroundColor: const Color(0xFFB69B7C)),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductListScreen(
                            category: item["name"]!,
                            products: categoryProducts,
                          ),
                        ),
                      );
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFB69B7C), Color(0xFFD4B595)]),
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: const Color(0xFFB69B7C).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                          ),
                          child: Icon(iconData, size: screenWidth < 400 ? 28 : 32, color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        Text(item["name"]!, style: TextStyle(fontSize: screenWidth < 400 ? 13 : 14, fontWeight: FontWeight.bold, color: const Color(0xFF2C1810))),
                        const SizedBox(height: 4),
                        const Text("Shop Now", style: TextStyle(fontSize: 11, color: Color(0xFFB69B7C), fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}