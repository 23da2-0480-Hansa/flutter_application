class CartItem {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  
  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
  });
}

// Global cart variables
List<CartItem> cartItems = [];
List<int> cartQuantities = [];

// Function to clear cart after order
void clearCart() {
  cartItems.clear();
  cartQuantities.clear();
}