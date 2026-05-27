import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/cart.dart';
import 'product_detail_screen.dart';
import 'product_list_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool showAll = false;
  bool _isLoading = true;
  List<Product> _allProducts = [];
  
  // Flash Sale Timer
  Duration _timeLeft = const Duration(hours: 23, minutes: 59, seconds: 59);
  Timer? _timer;
  
  // Advertisement slideshow
  int _currentAdIndex = 0;
  late PageController _adPageController;
  
  // Search History
  List<String> _searchHistory = [];
  final TextEditingController _searchController = TextEditingController();
  
  // Advertisement images
  final List<Map<String, String>> advertisements = [
    {"image": "https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=800", "title": "Winter Collection", "subtitle": "Up to 50% Off", "button": "Shop Now"},
    {"image": "https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?w=800", "title": "New Arrivals", "subtitle": "Fresh Collection 2026", "button": "Explore"},
    {"image": "https://images.unsplash.com/photo-1483985988355-763728e1935b?w=800", "title": "Luxury Week", "subtitle": "Free Shipping on Orders 100+", "button": "Shop Now"},
    {"image": "https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=800", "title": "Spring Sale", "subtitle": "Extra 15% Off", "button": "Join Now"},
  ];

  // Categories
  final List<Map<String, dynamic>> categories = [
    {"name": "Men", "icon": Icons.man, "category": "Men"},
    {"name": "Women", "icon": Icons.woman, "category": "Women"},
    {"name": "Kids", "icon": Icons.child_care, "category": "Kids"},
    {"name": "Accessories", "icon": Icons.watch, "category": "Accessories"},
    {"name": "Home", "icon": Icons.home, "category": "Home"},
    {"name": "Electronics", "icon": Icons.electrical_services, "category": "Electronics"},
    {"name": "Sports", "icon": Icons.sports_soccer, "category": "Sports"},
    {"name": "Beauty", "icon": Icons.spa, "category": "Beauty"},
    {"name": "Books", "icon": Icons.book, "category": "Books"},
    {"name": "Shoes", "icon": Icons.shopping_bag, "category": "Shoes"},
    {"name": "Bags", "icon": Icons.shopping_bag, "category": "Bags"},
    {"name": "Watches", "icon": Icons.watch, "category": "Watches"},
    {"name": "Jewelry", "icon": Icons.diamond, "category": "Jewelry"},
    {"name": "Perfumes", "icon": Icons.spa, "category": "Perfumes"},
    {"name": "Toys", "icon": Icons.toys, "category": "Toys"},
  ];

  // Flash Sale Products
  List<Product> flashSaleProducts = [];

  // Luxury color scheme
  final Color primaryGold = const Color(0xFFB69B7C);
  final Color secondaryGold = const Color(0xFFD4B595);
  final Color darkBrown = const Color(0xFF2C1810);
  final Color lightBg = const Color(0xFFFAF6F1);
  final Color cream = const Color(0xFFF5E6D3);

  @override
  void initState() {
    super.initState();
    _adPageController = PageController();
    _startAdSlideshow();
    _startTimer();
    _loadSearchHistory();
    _loadProductsFromFirebase();
  }

  Future<void> _loadProductsFromFirebase() async {
    setState(() {
      _isLoading = true;
    });

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('products')
          .get();

      List<Product> fetchedProducts = [];
      List<Product> fetchedFlashProducts = [];

      if (snapshot.docs.isNotEmpty) {
        for (var doc in snapshot.docs) {
          var data = doc.data() as Map<String, dynamic>;
          Product product = Product(
            id: doc.id,
            name: data['name'] ?? '',
            price: (data['price'] ?? 0).toDouble(),
            image: data['imageUrl'] ?? '',
            category: data['category'] ?? 'All',
            description: data['description'] ?? '',
            originalPrice: data['originalPrice']?.toDouble(),
            discount: data['discount'],
          );
          fetchedProducts.add(product);
          
          // Add to flash sale if on sale
          if (product.isOnSale && fetchedFlashProducts.length < 8) {
            fetchedFlashProducts.add(product);
          }
        }
      } else {
        // Use local products if Firebase is empty
        fetchedProducts = getAllLocalProducts();
        fetchedFlashProducts = getFlashSaleProducts();
      }

      setState(() {
        _allProducts = fetchedProducts;
        flashSaleProducts = fetchedFlashProducts;
      });
    } catch (e) {
      print('Error loading products: $e');
      setState(() {
        _allProducts = getAllLocalProducts();
        flashSaleProducts = getFlashSaleProducts();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Product> getAllLocalProducts() {
    return [
      Product(id: '1', name: "Leather Jacket", price: 59.99, 
          image: "https://images.unsplash.com/photo-1551028719-00167b16eac5?w=400", 
          category: "Men", 
          description: "Stylish genuine leather jacket",
          originalPrice: 129.99, discount: 54),
      Product(id: '2', name: "Premium Boots", price: 69.99, 
          image: "https://images.unsplash.com/photo-1547941126-3d5322b218b0?w=400", 
          category: "Men", 
          description: "High quality leather boots",
          originalPrice: 149.99, discount: 53),
      Product(id: '3', name: "Premium Hoodie", price: 39.99, 
          image: "https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=400", 
          category: "Men", 
          description: "Comfortable cotton hoodie",
          originalPrice: 79.99, discount: 50),
      Product(id: '4', name: "Designer Blazer", price: 79.99, 
          image: "https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=400", 
          category: "Men", 
          description: "Elegant blazer for formal occasions",
          originalPrice: 199.99, discount: 60),
      Product(id: '5', name: "Silk Tie", price: 9.99, 
          image: "https://images.unsplash.com/photo-1589756823695-278bc923f962?w=400", 
          category: "Men", 
          description: "Premium silk tie",
          originalPrice: 29.99, discount: 67),
      Product(id: '6', name: "Leather Bag", price: 19.99, 
          image: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400", 
          category: "Men", 
          description: "Genuine leather belt",
          originalPrice: 49.99, discount: 60),
      Product(id: '7', name: "Designer Windbreaker", price: 49.99, 
          image: "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=400", 
          category: "Women", 
          description: "Lightweight windbreaker"),
      Product(id: '8', name: "Designer Heels", price: 189.99, 
          image: "https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=400", 
          category: "Women", 
          description: "Elegant designer heels"),
      Product(id: '10', name: "Luxury Handbag", price: 299.99, 
          image: "https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=400", 
          category: "Women", 
          description: "Luxury designer handbag"),
      Product(id: '11', name: "Kids Designer Dress", price: 49.99, 
          image: "https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=400", 
          category: "Kids", 
          description: "Beautiful designer dress for kids"),
      Product(id: '12', name: "Kids Premium Jeans", price: 39.99, 
          image: "https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=400", 
          category: "Kids", 
          description: "Comfortable premium jeans"),
      Product(id: '15', name: "Luxury Watch", price: 499.99, 
          image: "https://images.unsplash.com/photo-1524805444758-089113d48a6d?w=400", 
          category: "Accessories", 
          description: "Premium luxury watch"),
      Product(id: '16', name: "Designer Sunglasses", price: 199.99, 
          image: "https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=400", 
          category: "Accessories", 
          description: "UV protection sunglasses"),
      Product(id: '17', name: "Premium Leather Bag", price: 299.99, 
          image: "https://images.unsplash.com/photo-1547941126-3d5322b218b0?w=400", 
          category: "Accessories", 
          description: "Genuine leather bag"),
      Product(id: '18', name: "Designer Cap", price: 49.99, 
          image: "https://images.unsplash.com/photo-1529374255404-311a2a4f1fd9?w=400", 
          category: "Accessories", 
          description: "Stylish designer cap"),
      Product(id: '19', name: "Smart TV", price: 599.99, 
          image: "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?w=500", 
          category: "Electronics", 
          description: "4K Ultra HD Smart TV"),
      Product(id: '20', name: "Wireless Headphones", price: 89.99, 
          image: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500", 
          category: "Electronics", 
          description: "Noise cancelling headphones"),
      Product(id: '21', name: "Sofa", price: 499.99, 
          image: "https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=500", 
          category: "Home", 
          description: "Comfortable modern sofa"),
      Product(id: '22', name: "Coffee Table", price: 199.99, 
          image: "https://images.unsplash.com/photo-1532372320572-cda25653a26d?w=500", 
          category: "Home", 
          description: "Elegant coffee table"),
      Product(id: '23', name: "Football", price: 29.99, 
          image: "https://images.unsplash.com/photo-1517649763962-0c623066013b?w=500", 
          category: "Sports", 
          description: "Professional football"),
      Product(id: '24', name: "Yoga Mat", price: 24.99, 
          image: "https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?w=500", 
          category: "Sports", 
          description: "Non-slip yoga mat"),
      Product(id: '25', name: "Face Cream", price: 39.99, 
          image: "https://images.unsplash.com/photo-1556228720-195a672e8a03?w=500", 
          category: "Beauty", 
          description: "Anti-aging face cream"),
      Product(id: '26', name: "Lipstick", price: 19.99, 
          image: "https://images.unsplash.com/photo-1586495777744-4413f21062fa?w=500", 
          category: "Beauty", 
          description: "Long-lasting lipstick"),
      Product(id: '27', name: "Novel Book", price: 14.99, 
          image: "https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=500", 
          category: "Books", 
          description: "Bestseller novel"),
      Product(id: '28', name: "Cook Book", price: 24.99, 
          image: "https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=500", 
          category: "Books", 
          description: "Gourmet recipes"),
      Product(id: '29', name: "Running Shoes", price: 89.99, 
          image: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500", 
          category: "Shoes", 
          description: "Comfortable running shoes"),
      Product(id: '30', name: "Sports Shoes", price: 69.99, 
          image: "https://images.pexels.com/photos/2529148/pexels-photo-2529148.jpeg?w=500", 
          category: "Shoes", 
          description: "Professional sports shoes"),
      Product(id: '31', name: "Backpack", price: 59.99, 
          image: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400", 
          category: "Bags", 
          description: "Durable backpack"),
      Product(id: '32', name: "Handbag", price: 199.99, 
          image: "https://images.pexels.com/photos/1152077/pexels-photo-1152077.jpeg?w=500", 
          category: "Bags", 
          description: "Designer handbag"),
      Product(id: '33', name: "Smart Watch", price: 199.99, 
          image: "https://images.unsplash.com/photo-1579586337278-3befd40fd17a?w=400", 
          category: "Watches", 
          description: "Fitness smart watch"),
      Product(id: '34', name: "Gold Necklace", price: 299.99, 
          image: "https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?w=400", 
          category: "Jewelry", 
          description: "18K gold necklace"),
      Product(id: '35', name: "Gold Bracelet", price: 199.99, 
          image: "https://images.unsplash.com/photo-1611591437281-460bfbe1220a?w=400", 
          category: "Jewelry", 
          description: "Elegant gold bracelet"),
      Product(id: '36', name: "Men's Perfume", price: 59.99, 
          image: "https://images.unsplash.com/photo-1523293182086-7651a899d37f?w=400", 
          category: "Perfumes", 
          description: "Long-lasting fragrance"),
    ];
  }

  List<Product> getFlashSaleProducts() {
    return [
      Product(id: 'f1', name: "Smart Watch", price: 199.99, 
          image: "https://images.pexels.com/photos/437037/pexels-photo-437037.jpeg?w=500", 
          category: "Electronics", 
          originalPrice: 399.99, discount: 50),
      Product(id: 'f2', name: "Designer Bag", price: 149.99, 
          image: "https://images.pexels.com/photos/1152077/pexels-photo-1152077.jpeg?w=500", 
          category: "Accessories", 
          originalPrice: 299.99, discount: 50),
      Product(id: 'f3', name: "Running Shoes", price: 89.99, 
          image: "https://images.pexels.com/photos/2529148/pexels-photo-2529148.jpeg?w=500", 
          category: "Sports", 
          originalPrice: 179.99, discount: 50),
      Product(id: 'f4', name: "Sofa Set", price: 499.99,
          image: "https://images.pexels.com/photos/276583/pexels-photo-276583.jpeg?w=500", 
          category: "Home", originalPrice: 999.99, discount: 50),
      Product(id: 'f5', name: "Gaming Headset", price: 79.99, 
          image: "https://images.pexels.com/photos/2115257/pexels-photo-2115257.jpeg?w=500", 
          category: "Electronics", originalPrice: 159.99, discount: 50),
      Product(id: 'f6', name: "Fitness Band", price: 49.99, 
          image: "https://images.pexels.com/photos/1954524/pexels-photo-1954524.jpeg?w=500", 
          category: "Sports", originalPrice: 99.99, discount: 50),
      Product(id: '36', name: "Men's Perfume", price: 59.99, 
          image: "https://images.unsplash.com/photo-1523293182086-7651a899d37f?w=400", 
          category: "Perfumes", 
          description: "Long-lasting fragrance"),
    ];
  }

  void _loadSearchHistory() {
    _searchHistory = [
      "Leather Jacket",
      "Smart Watch",
      "Designer Bag",
      "Running Shoes",
      "Luxury Watch",
    ];
  }

  void _saveToHistory(String query) {
    if (query.trim().isEmpty) return;
    setState(() {
      _searchHistory.remove(query);
      _searchHistory.insert(0, query);
      if (_searchHistory.length > 5) {
        _searchHistory = _searchHistory.take(5).toList();
      }
    });
  }

  void _clearHistory() {
    setState(() {
      _searchHistory.clear();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_timeLeft.inSeconds > 0) {
            _timeLeft = Duration(seconds: _timeLeft.inSeconds - 1);
          } else {
            _timer?.cancel();
          }
        });
      }
    });
  }

  void _startAdSlideshow() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _currentAdIndex = (_currentAdIndex + 1) % advertisements.length;
          _adPageController.animateToPage(
            _currentAdIndex,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
          );
        });
        _startAdSlideshow();
      }
    });
  }

  void _showSearchDialog() {
    String searchQuery = "";
    List<Product> searchResults = [];
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: Colors.white.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.9),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: primaryGold.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: primaryGold, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              autofocus: true,
                              onChanged: (value) {
                                setDialogState(() {
                                  searchQuery = value;
                                  if (value.isEmpty) {
                                    searchResults = [];
                                  } else {
                                    searchResults = _allProducts
                                        .where((product) => product.name
                                            .toLowerCase()
                                            .contains(value.toLowerCase()))
                                        .toList();
                                  }
                                });
                              },
                              decoration: InputDecoration(
                                hintText: "Search products...",
                                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (searchQuery.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                setDialogState(() {
                                  searchQuery = "";
                                  searchResults = [];
                                });
                              },
                              child: Icon(Icons.clear, color: Colors.grey.shade400, size: 20),
                            ),
                        ],
                      ),
                    ),
                    
                    Expanded(
                      child: searchQuery.isNotEmpty
                          ? searchResults.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.not_interested, size: 50, color: Colors.grey.shade300),
                                      const SizedBox(height: 10),
                                      Text("No products found", style: TextStyle(color: Colors.grey.shade500)),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  itemCount: searchResults.length,
                                  itemBuilder: (context, index) {
                                    final product = searchResults[index];
                                    return GestureDetector(
                                      onTap: () {
                                        _saveToHistory(product.name);
                                        Navigator.pop(context);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ProductDetailScreen(product: product),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                        child: Row(
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.network(
                                                product.image,
                                                width: 45,
                                                height: 45,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Container(
                                                    width: 45,
                                                    height: 45,
                                                    color: cream,
                                                    child: const Icon(Icons.image_not_supported, size: 25),
                                                  );
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(product.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: darkBrown)),
                                                  Text("\$${product.price.toStringAsFixed(2)}", style: TextStyle(fontSize: 12, color: primaryGold)),
                                                ],
                                              ),
                                            ),
                                            Icon(Icons.arrow_forward_ios, size: 14, color: primaryGold),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                )
                          : Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("Recent Searches", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: darkBrown)),
                                      if (_searchHistory.isNotEmpty)
                                        GestureDetector(
                                          onTap: _clearHistory,
                                          child: Text("Clear All", style: TextStyle(fontSize: 12, color: Colors.red.shade300)),
                                        ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: _searchHistory.isEmpty
                                      ? Center(child: Text("No recent searches", style: TextStyle(color: Colors.grey.shade500)))
                                      : ListView.builder(
                                          itemCount: _searchHistory.length,
                                          itemBuilder: (context, index) {
                                            final historyItem = _searchHistory[index];
                                            return ListTile(
                                              leading: Icon(Icons.history, size: 18, color: primaryGold),
                                              title: Text(historyItem, style: TextStyle(fontSize: 13, color: darkBrown)),
                                              trailing: Icon(Icons.arrow_forward_ios, size: 14, color: primaryGold),
                                              onTap: () {
                                                _saveToHistory(historyItem);
                                                Navigator.pop(context);
                                                final product = _allProducts.firstWhere(
                                                  (p) => p.name == historyItem,
                                                  orElse: () => _allProducts.first,
                                                );
                                                Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)));
                                              },
                                              dense: true,
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _adPageController.dispose();
    _timer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Widget categoryItem(Map<String, dynamic> category) {
    return GestureDetector(
      onTap: () {
        List<Product> categoryProducts = _allProducts
            .where((p) => p.category == category["category"])
            .toList();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductListScreen(
              category: category["name"],
              products: categoryProducts,
            ),
          ),
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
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
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(category["icon"], size: 28, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            category["name"],
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: darkBrown),
          ),
        ],
      ),
    );
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inHours)}:${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    
    int crossAxisCount = screenWidth < 400 ? 2 : (screenWidth < 600 ? 2 : 4);
    double childAspectRatio = 0.75;

    List<Product> displayProducts = showAll ? _allProducts : _allProducts.take(6).toList();

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: primaryGold.withOpacity(0.2),
        leading: IconButton(
          icon: Icon(Icons.menu, color: darkBrown),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primaryGold, secondaryGold]),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.3), blurRadius: 6)],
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
        centerTitle: true,
        actions: [
          IconButton(icon: Icon(Icons.search, color: darkBrown), onPressed: _showSearchDialog),
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_bag_outlined, color: darkBrown),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              ),
              if (cartItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: primaryGold, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text('${cartItems.length}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB69B7C))))
          : SingleChildScrollView(
              padding: EdgeInsets.all(isTablet ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("CATEGORIES", style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 3)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) => SizedBox(width: 80, child: categoryItem(categories[index])),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // FLASH SALE Section
                  if (flashSaleProducts.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.red.shade700, const Color(0xFF6B1615)]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(children: [Icon(Icons.flash_on, color: Colors.white, size: 28), const SizedBox(width: 8), Text("FLASH SALE", style: TextStyle(fontSize: isTablet ? 22 : 18, fontWeight: FontWeight.bold, color: Colors.white))]),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                                child: Row(children: [Icon(Icons.timer, color: Colors.red.shade700, size: 16), const SizedBox(width: 4), Text(_formatTime(_timeLeft), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red.shade700))]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text("Limited Time Offer! Up to 50% Off", style: TextStyle(fontSize: 12, color: Colors.white70)),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 220,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: flashSaleProducts.length,
                              itemBuilder: (context, index) {
                                final product = flashSaleProducts[index];
                                return Container(
                                  width: 160,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                                  child: Column(
                                    children: [
                                      Stack(children: [
                                        ClipRRect(
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                          child: Image.network(
                                            product.image, 
                                            height: 120, 
                                            width: double.infinity, 
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Container(height: 120, color: cream, child: Icon(Icons.image_not_supported))
                                          ),
                                        ),
                                        Positioned(
                                          top: 8, left: 8,
                                          child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red.shade700, borderRadius: BorderRadius.circular(8)), child: Text("-${product.discountPercent}%", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
                                        ),
                                      ]),
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Column(
                                          children: [
                                            Text(product.name, maxLines: 1, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: darkBrown)),
                                            Row(children: [
                                              Text("\$${product.price.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red.shade700)),
                                              if (product.originalPrice != null) ...[
                                                const SizedBox(width: 8),
                                                Text("\$${product.originalPrice!.toStringAsFixed(2)}", style: TextStyle(decoration: TextDecoration.lineThrough, fontSize: 10, color: Colors.grey)),
                                              ],
                                            ]),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // ADVERTISEMENT SLIDESHOW
                  SizedBox(
                    height: isTablet ? 200 : 160,
                    child: PageView.builder(
                      controller: _adPageController,
                      onPageChanged: (index) => setState(() => _currentAdIndex = index),
                      itemCount: advertisements.length,
                      itemBuilder: (context, index) {
                        final ad = advertisements[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4))]),
                          child: Stack(children: [
                            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(ad["image"]!, width: double.infinity, height: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: primaryGold))),
                            Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: [Colors.black.withOpacity(0.6), Colors.transparent, Colors.black.withOpacity(0.3)]))),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text(ad["title"]!, style: TextStyle(fontSize: isTablet ? 28 : 22, fontWeight: FontWeight.bold, color: Colors.white)),
                                Text(ad["subtitle"]!, style: TextStyle(fontSize: isTablet ? 16 : 14, color: Colors.white70)),
                                Container(margin: const EdgeInsets.only(top: 15), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), decoration: BoxDecoration(color: primaryGold, borderRadius: BorderRadius.circular(25)), child: Text(ad["button"]!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
                              ]),
                            ),
                          ]),
                        );
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(advertisements.length, (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentAdIndex == index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(color: _currentAdIndex == index ? primaryGold : Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
                    )),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("FEATURED COLLECTION", style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.w600, color: darkBrown, letterSpacing: 1)),
                      GestureDetector(
                        onTap: () => setState(() => showAll = !showAll),
                        child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(20)), child: Text(showAll ? "Show Less" : "View All", style: TextStyle(color: primaryGold, fontWeight: FontWeight.w600))),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayProducts.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: isTablet ? 10 : 6,
                      mainAxisSpacing: isTablet ? 10 : 16,
                      childAspectRatio: childAspectRatio,
                    ),
                    itemBuilder: (context, index) {
                      final product = displayProducts[index];
                      return GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
                        child: Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), boxShadow: [BoxShadow(color: primaryGold.withOpacity(0.9), blurRadius: 8, offset: const Offset(10, 4))]),
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                  child: Image.network(
                                    product.image, 
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(child: Icon(Icons.image_not_supported, color: primaryGold))
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4),
                                child: Column(
                                  children: [
                                    Text(product.name, maxLines: 1, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: darkBrown)),
                                    Text(product.category, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("\$${product.price.toStringAsFixed(2)}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryGold)),
                                        Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(color: cream, shape: BoxShape.circle), child: Icon(Icons.favorite_border, size: 16, color: primaryGold)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}