import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // Luxury color scheme
  static const Color primaryGold = Color(0xFFB69B7C);
  static const Color secondaryGold = Color(0xFFD4B595);
  static const Color darkBrown = Color(0xFF2C1810);
  static const Color lightBg = Color(0xFFFAF6F1);
  static const Color cream = Color(0xFFF5E6D3);

  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _getCurrentUserAndLoadOrders();
  }

  Future<void> _getCurrentUserAndLoadOrders() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _userId = user.uid;
      });
      await _loadOrders();
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadOrders() async {
    if (_userId == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: _userId)
          .orderBy('orderDate', descending: true)
          .get();

      List<Map<String, dynamic>> fetchedOrders = [];

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        
        // Format the date
        String orderDate = "";
        if (data['orderDate'] != null) {
          Timestamp timestamp = data['orderDate'] as Timestamp;
          DateTime date = timestamp.toDate();
          orderDate = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        } else if (data['orderDateReadable'] != null) {
          orderDate = data['orderDateReadable'].toString().split(' ')[0];
        } else {
          orderDate = DateTime.now().toString().split(' ')[0];
        }

        fetchedOrders.add({
          'id': doc.id,
          'orderId': data['orderId'] ?? doc.id.substring(0, 8),
          'date': orderDate,
          'total': data['totalAmount'] ?? 0,
          'status': data['status'] ?? 'pending',
          'items': data['itemCount'] ?? 0,
          'paymentMethod': data['paymentMethod'] ?? 'Cash on Delivery',
          'shippingAddress': data['shippingAddress'] ?? 'No address',
          'phoneNumber': data['phoneNumber'] ?? 'No phone',
          'itemsList': data['items'] ?? [],
        });
      }

      setState(() {
        _orders = fetchedOrders;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading orders: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch(status.toLowerCase()) {
      case "delivered":
        return const Color(0xFF4CAF50);
      case "processing":
        return const Color(0xFFFF9800);
      case "shipped":
        return const Color(0xFF2196F3);
      case "cancelled":
        return const Color(0xFFF44336);
      case "pending":
        return const Color(0xFFFF9800);
      default:
        return Colors.grey;
    }
  }

  String _getStatusDisplayName(String status) {
    switch(status.toLowerCase()) {
      case "delivered":
        return "Delivered";
      case "processing":
        return "Processing";
      case "shipped":
        return "Shipped";
      case "cancelled":
        return "Cancelled";
      case "pending":
        return "Pending";
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        title: const Text(
          "MY ORDERS",
          style: TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: primaryGold.withOpacity(0.2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: darkBrown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
              ),
            )
          : _orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(30),
                        decoration: const BoxDecoration(
                          color: cream,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          size: isTablet ? 80 : 60,
                          color: primaryGold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "No orders yet",
                        style: TextStyle(
                          fontSize: isTablet ? 24 : 20,
                          fontWeight: FontWeight.w600,
                          color: darkBrown,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Start shopping to place your first order",
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(isTablet ? 24 : 16),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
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
                      child: ListTile(
                        contentPadding: EdgeInsets.all(isTablet ? 20 : 16),
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cream,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            Icons.receipt_outlined,
                            size: isTablet ? 30 : 24,
                            color: primaryGold,
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              "#${order['orderId']}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: isTablet ? 18 : 16,
                                color: darkBrown,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(order['status']).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _getStatusDisplayName(order['status']),
                                style: TextStyle(
                                  color: _getStatusColor(order['status']),
                                  fontWeight: FontWeight.w600,
                                  fontSize: isTablet ? 12 : 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: isTablet ? 16 : 14,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  order['date'],
                                  style: TextStyle(
                                    fontSize: isTablet ? 14 : 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: isTablet ? 16 : 14,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  "${order['items']} ${order['items'] == 1 ? 'item' : 'items'}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 14 : 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "\$${order['total'].toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: isTablet ? 20 : 18,
                                fontWeight: FontWeight.bold,
                                color: primaryGold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: isTablet ? 16 : 14,
                              color: primaryGold,
                            ),
                          ],
                        ),
                        onTap: () {
                          _showOrderDetails(context, order, isTablet);
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _showOrderDetails(BuildContext context, Map<String, dynamic> order, bool isTablet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: isTablet ? 600 : 500,
          decoration: const BoxDecoration(
            color: lightBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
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
                    const SizedBox(height: 20),
                    Text(
                      "Order Details",
                      style: TextStyle(
                        fontSize: isTablet ? 22 : 20,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isTablet ? 24 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow("Order ID", "#${order['orderId']}", isTablet),
                      _buildDetailRow("Date", order['date'], isTablet),
                      _buildDetailRow("Items", "${order['items']} ${order['items'] == 1 ? 'item' : 'items'}", isTablet),
                      _buildDetailRow("Total Amount", "\$${order['total'].toStringAsFixed(2)}", isTablet),
                      _buildDetailRow("Payment Method", order['paymentMethod'], isTablet),
                      _buildDetailRow("Status", _getStatusDisplayName(order['status']), isTablet, 
                        statusColor: _getStatusColor(order['status'])),
                      const SizedBox(height: 20),
                      const Divider(color: cream),
                      const SizedBox(height: 20),
                      Text(
                        "Shipping Information",
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          color: darkBrown,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        order['shippingAddress'],
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Phone: ${order['phoneNumber']}",
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(color: cream),
                      const SizedBox(height: 20),
                      Text(
                        "Order Items",
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          color: darkBrown,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...(order['itemsList'] as List).map((item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cream,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  item['imageUrl'] ?? '',
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.image_not_supported),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name'] ?? 'Product',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: isTablet ? 14 : 12,
                                        color: darkBrown,
                                      ),
                                    ),
                                    Text(
                                      "Quantity: ${item['quantity'] ?? 1}",
                                      style: TextStyle(
                                        fontSize: isTablet ? 12 : 10,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                "\$${item['price']?.toStringAsFixed(2) ?? '0.00'}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: isTablet ? 14 : 12,
                                  color: primaryGold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, bool isTablet, {Color? statusColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 15 : 13,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 15 : 13,
              fontWeight: FontWeight.w600,
              color: statusColor ?? darkBrown,
            ),
          ),
        ],
      ),
    );
  }
}