import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String image;
  final String category;
  final String description;
  final double? originalPrice;
  final int? discount;
  final int? stock;           // Added stock quantity
  final bool? isFeatured;     // Added featured flag
  final List<String>? sizes;  // Added available sizes
  final List<String>? colors; // Added available colors
  final String? brand;        // Added brand name
  final double? rating;       // Added average rating
  final int? reviewCount;     // Added review count
  final DateTime? createdAt;  // Added creation date
  final DateTime? updatedAt;  // Added update date

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.category = "All",
    this.description = "",
    this.originalPrice,
    this.discount,
    this.stock,
    this.isFeatured = false,
    this.sizes,
    this.colors,
    this.brand,
    this.rating,
    this.reviewCount,
    this.createdAt,
    this.updatedAt,
  });
  
  // Check if product is on sale
  bool get isOnSale => originalPrice != null && originalPrice! > price;
  
  // Get discount percentage
  int get discountPercent {
    if (originalPrice != null && originalPrice! > 0) {
      return ((1 - (price / originalPrice!)) * 100).round();
    }
    return discount ?? 0;
  }
  
  // Get formatted original price
  String get formattedOriginalPrice {
    if (originalPrice != null) {
      return "\$${originalPrice!.toStringAsFixed(2)}";
    }
    return "";
  }
  
  // Get formatted price
  String get formattedPrice => "\$${price.toStringAsFixed(2)}";
  
  // Check if product is in stock
  bool get isInStock => stock == null || stock! > 0;
  
  // Check if product is featured
  bool get featured => isFeatured ?? false;
  
  // Get stock status text
  String get stockStatus {
    if (stock == null) return "In Stock";
    if (stock! > 10) return "In Stock";
    if (stock! > 0) return "Only ${stock} left";
    return "Out of Stock";
  }
  
  // Get stock status color
  Color get stockStatusColor {
    if (stock == null) return Colors.green;
    if (stock! > 10) return Colors.green;
    if (stock! > 0) return Colors.orange;
    return Colors.red;
  }
  
  // Get available sizes list
  List<String> get availableSizes => sizes ?? ["S", "M", "L", "XL", "XXL"];
  
  // Get available colors list (default colors if not specified)
  List<Color> get availableColors {
    if (colors != null && colors!.isNotEmpty) {
      return colors!.map((colorHex) {
        try {
          return Color(int.parse(colorHex));
        } catch (e) {
          return const Color(0xFFB69B7C);
        }
      }).toList();
    }
    return [
      const Color(0xFFB69B7C),  // Gold
      const Color(0xFFD4B595),  // Light Gold
      const Color(0xFF2C1810),  // Brown
      const Color(0xFF0A2A4A),  // Navy
      const Color(0xFF4A4A00),  // Olive
    ];
  }
  
  // Format rating for display
  String get formattedRating {
    if (rating == null) return "0.0";
    return rating!.toStringAsFixed(1);
  }
  
  // Factory method to create Product from JSON (Firebase)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? json['productId'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      image: json['imageUrl'] ?? json['image'] ?? '',
      category: json['category'] ?? 'All',
      description: json['description'] ?? '',
      originalPrice: json['originalPrice'] != null ? (json['originalPrice'] as num).toDouble() : null,
      discount: json['discount'],
      stock: json['stock'],
      isFeatured: json['isFeatured'] ?? false,
      sizes: json['sizes'] != null ? List<String>.from(json['sizes']) : null,
      colors: json['colors'] != null ? List<String>.from(json['colors']) : null,
      brand: json['brand'],
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      reviewCount: json['reviewCount'],
      createdAt: json['createdAt'] != null 
          ? (json['createdAt'] as Timestamp).toDate() 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? (json['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }
  
  // Convert Product to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': image,
      'category': category,
      'description': description,
      'originalPrice': originalPrice,
      'discount': discount,
      'stock': stock,
      'isFeatured': isFeatured,
      'sizes': sizes,
      'colors': colors,
      'brand': brand,
      'rating': rating,
      'reviewCount': reviewCount,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
  
  // Create a copy of product with updated values
  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? image,
    String? category,
    String? description,
    double? originalPrice,
    int? discount,
    int? stock,
    bool? isFeatured,
    List<String>? sizes,
    List<String>? colors,
    String? brand,
    double? rating,
    int? reviewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      image: image ?? this.image,
      category: category ?? this.category,
      description: description ?? this.description,
      originalPrice: originalPrice ?? this.originalPrice,
      discount: discount ?? this.discount,
      stock: stock ?? this.stock,
      isFeatured: isFeatured ?? this.isFeatured,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      brand: brand ?? this.brand,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Helper function to get all products
List<Product> getAllProducts() {
  return productsList;
}

// Helper function to get products by category
List<Product> getProductsByCategory(String category) {
  if (category == "All") {
    return productsList;
  }
  return productsList.where((product) => product.category == category).toList();
}

// Helper function to get featured products
List<Product> getFeaturedProducts() {
  return productsList.where((product) => product.featured).toList();
}

// Helper function to get sale products
List<Product> getSaleProducts() {
  return productsList.where((product) => product.isOnSale).toList();
}

// Helper function to search products
List<Product> searchProducts(String query) {
  if (query.isEmpty) return productsList;
  return productsList.where((product) => 
    product.name.toLowerCase().contains(query.toLowerCase()) ||
    product.category.toLowerCase().contains(query.toLowerCase()) ||
    (product.brand?.toLowerCase().contains(query.toLowerCase()) ?? false)
  ).toList();
}

// Sample products list
List<Product> productsList = [
  Product(
    id: '1',
    name: "Leather Jacket",
    price: 59.99,
    image: "assets/images/jakets.jpg",
    category: "Men",
    description: "Stylish genuine leather jacket perfect for casual and formal occasions. Made with premium quality materials.",
    originalPrice: 129.99,
    discount: 54,
    stock: 25,
    isFeatured: true,
    brand: "Royal Collection",
    rating: 4.8,
    reviewCount: 128,
  ),
  // Update your product list with correct filenames (no spaces)
  Product(
    id: '1',
    name: "Leather Jacket",
    price: 59.99,
    image: "assets/images/jakets.jpg",
    category: "Men",
    description: "Stylish genuine leather jacket perfect for casual and formal occasions.",
  ),
  Product(
    id: '2',
    name: "Premium Boots",
    price: 69.99,
    image: "assets/images/boots.jpg",
    category: "Men",
    description: "High quality leather boots for all weather conditions.",
  ),
  Product(
    id: '3',
    name: "Premium Hoodie",
    price: 39.99,
    image: "assets/images/hoodie.png",
    category: "Men",
    description: "Comfortable cotton hoodie for everyday wear.",
  ),
  Product(
    id: '4',
    name: "Designer Blazer",
    price: 79.99,
    image: "assets/images/blazer.png",
    category: "Men",
    description: "Elegant blazer for formal occasions and parties.",
  ),
  Product(
    id: '5',
    name: "Silk Tie",
    price: 9.99,
    image: "assets/images/tie.jpg",
    category: "Men",
    description: "Premium silk tie available in multiple colors.",
  ),
  Product(
    id: '6',
    name: "Leather Belt",
    price: 19.99,
    image: "assets/images/belt.jpeg",
    category: "Men",
    description: "Genuine leather belt with premium buckle.",
  ),
  Product(
    id: '7',
    name: "Designer Windbreaker",
    price: 49.99,
    image: "assets/images/Windbreaker.jpg",
    category: "Women",
    description: "Lightweight windbreaker for outdoor activities.",
  ),
  Product(
    id: '8',
    name: "Designer Heels",
    price: 189.99,
    image: "assets/images/DesignerHeels.jpg",
    category: "Women",
    description: "Elegant designer heels for special occasions.",
  ),
  Product(
    id: '9',
    name: "Premium Skirt",
    price: 89.99,
    image: "assets/images/Premium Skirt.jpg",
    category: "Women",
    description: "Premium quality skirt for everyday wear.",
  ),
  Product(
    id: '10',
    name: "Luxury Handbag",
    price: 299.99,
    image: "assets/images/Luxury Handbag.jpg",
    category: "Women",
    description: "Luxury designer handbag made from premium leather.",
  ),
  Product(
    id: '11',
    name: "Kids Designer Dress",
    price: 49.99,
    image: "assets/images/kids_designer_dress.jpg",  // Fixed filename
    category: "Kids",
    description: "Beautiful designer dress for kids.",
  ),
  Product(
    id: '12',
    name: "Kids Premium Jeans",
    price: 39.99,
    image: "assets/images/kids_premium_jeans.jpg",  // Fixed filename
    category: "Kids",
    description: "Comfortable premium jeans for kids.",
  ),
  Product(
    id: '13',
    name: "Kids Designer Shoes",
    price: 59.99,
    image: "assets/images/kids_designer_shoes.jpg",  // Fixed filename
    category: "Kids",
    description: "Stylish shoes for kids.",
  ),
  Product(
    id: '14',
    name: "Kids Party Dress",
    price: 69.99,
    image: "assets/images/kids_party_dress.jpg",  // Fixed filename
    category: "Kids",
    description: "Perfect party wear for kids.",
  ),
  Product(
    id: '15',
    name: "Luxury Watch",
    price: 499.99,
    image: "assets/images/luxury_watch.jpg",  // Fixed filename
    category: "Accessories",
    description: "Premium luxury watch.",
  ),
  Product(
    id: '16',
    name: "Designer Sunglasses",
    price: 199.99,
    image: "assets/images/designer_sunglasses.jpg",  // Fixed filename
    category: "Accessories",
    description: "UV protection sunglasses.",
  ),
  Product(
    id: '17',
    name: "Premium Leather Bag",
    price: 299.99,
    image: "assets/images/premium_leather_bag.jpg",  // Fixed filename
    category: "Accessories",
    description: "Genuine leather bag.",
  ),
  Product(
    id: '18',
    name: "Designer Cap",
    price: 49.99,
    image: "assets/images/designer_cap.jpg",  // Fixed filename
    category: "Accessories",
    description: "Stylish designer cap.",
  ),
];
