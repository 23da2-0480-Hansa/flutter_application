import 'package:flutter/material.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {

  // Luxury color scheme
  Color primaryGold = const Color(0xFFB69B7C);
  Color secondaryGold = const Color(0xFFD4B595);
  Color darkBrown = const Color(0xFF2C1810);
  Color lightBg = const Color(0xFFFAF6F1);
  Color cream = const Color(0xFFF5E6D3);

  List<Map<String, String>> addresses = [
    {
      "name": "Maslama Fawzer",
      "address": "Kandy , Sri Lanka , NY 10001",
      "phone": "+94 77 615 2042",
      "type": "Home"
    },
    {
      "name": "Shahama Siyadh",
      "address": "Puttalam , Sri Lanka , CA 90001",
      "phone": "+94 75 135 9010",
      "type": "Office"
    },
    {
      "name": "Rusna Abdhul Majeedh",
      "address": "Nindhaoor , Sri Lanka , IL 60001",
      "phone": "+94 77 285 9237",
      "type": "Office"
    },
  ];

  void showAddressDialog({int? index}) {
    TextEditingController nameController = TextEditingController(
      text: index != null ? addresses[index]["name"] : ""
    );
    TextEditingController addressController = TextEditingController(
      text: index != null ? addresses[index]["address"] : ""
    );
    TextEditingController phoneController = TextEditingController(
      text: index != null ? addresses[index]["phone"] : ""
    );
    String selectedType = index != null ? addresses[index]["type"]! : "Home";

    showDialog(
      context: context,
      builder: (context) {
        // Get screen size for responsive design
        final screenWidth = MediaQuery.of(context).size.width;
        final isTablet = screenWidth > 600;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                index == null ? "Add Address" : "Edit Address",
                style: TextStyle(
                  color: darkBrown,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SizedBox(
                width: isTablet ? 400 : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        labelStyle: TextStyle(color: darkBrown),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryGold, width: 2),
                        ),
                        prefixIcon: Icon(Icons.person_outline, color: primaryGold),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: addressController,
                      decoration: InputDecoration(
                        labelText: "Address",
                        labelStyle: TextStyle(color: darkBrown),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryGold, width: 2),
                        ),
                        prefixIcon: Icon(Icons.location_on_outlined, color: primaryGold),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        labelText: "Phone Number",
                        labelStyle: TextStyle(color: darkBrown),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryGold, width: 2),
                        ),
                        prefixIcon: Icon(Icons.phone_outlined, color: primaryGold),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: cream),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedType,
                          isExpanded: true,
                          icon: Icon(Icons.arrow_drop_down, color: primaryGold),
                          items: ["Home", "Office", "Other"].map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(
                                type,
                                style: TextStyle(color: darkBrown),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedType = value!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade600,
                  ),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      if (index == null) {
                        addresses.add({
                          "name": nameController.text,
                          "address": addressController.text,
                          "phone": phoneController.text,
                          "type": selectedType,
                        });
                      } else {
                        addresses[index] = {
                          "name": nameController.text,
                          "address": addressController.text,
                          "phone": phoneController.text,
                          "type": selectedType,
                        };
                      }
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Save"),
                ),
              ],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: lightBg,

      appBar: AppBar(
        title: Text(
          "ADDRESS BOOK",
          style: TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        // ignore: deprecated_member_use
        shadowColor: primaryGold.withOpacity(0.2),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: darkBrown),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryGold,
        icon: const Icon(Icons.add),
        label: Text(
          "Add Address",
          style: TextStyle(
            fontSize: isTablet ? 16 : 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        onPressed: () {
          showAddressDialog();
        },
      ),

      body: addresses.isEmpty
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
                      Icons.location_on_outlined,
                      size: isTablet ? 80 : 60,
                      color: primaryGold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "No addresses saved",
                    style: TextStyle(
                      fontSize: isTablet ? 24 : 20,
                      fontWeight: FontWeight.w600,
                      color: darkBrown,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Add your first address to get started",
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
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final item = addresses[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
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
                        item["type"] == "Home" 
                          ? Icons.home_outlined
                          : item["type"] == "Office"
                            ? Icons.business_outlined
                            : Icons.place_outlined,
                        color: primaryGold,
                        size: isTablet ? 30 : 24,
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          item["name"]!,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isTablet ? 18 : 16,
                            color: darkBrown,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            // ignore: deprecated_member_use
                            color: primaryGold.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item["type"]!,
                            style: TextStyle(
                              color: primaryGold,
                              fontSize: isTablet ? 12 : 10,
                              fontWeight: FontWeight.w600,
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
                              Icons.location_on_outlined,
                              size: isTablet ? 16 : 14,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                item["address"]!,
                                style: TextStyle(
                                  fontSize: isTablet ? 14 : 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              size: isTablet ? 16 : 14,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              item["phone"]!,
                              style: TextStyle(
                                fontSize: isTablet ? 14 : 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.edit_outlined,
                            color: primaryGold,
                          ),
                          onPressed: () {
                            showAddressDialog(index: index);
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Color.fromARGB(255, 182, 155, 124),
                          ),
                          onPressed: () {
                            _showDeleteDialog(context, index, isTablet);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showDeleteDialog(BuildContext context, int index, bool isTablet) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "Delete Address",
            style: TextStyle(
              color: darkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            "Are you sure you want to delete this address?",
            style: TextStyle(color: Colors.grey.shade600),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey.shade600,
              ),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 182, 155, 124),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                setState(() {
                  addresses.removeAt(index);
                });
                Navigator.pop(context);
              },
              child: const Text("Delete"),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        );
      },
    );
  }
}