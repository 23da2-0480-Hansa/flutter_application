import 'package:flutter/material.dart';

// Global dark mode state
bool isDarkModeGlobal = false;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Color primaryGold = const Color(0xFFB69B7C);
  final Color secondaryGold = const Color(0xFFD4B595);
  final Color darkBrown = const Color(0xFF2C1810);
  final Color lightBg = const Color(0xFFFAF6F1);
  final Color cream = const Color(0xFFF5E6D3);
  final Color darkBg = const Color(0xFF121212);
  final Color darkCard = const Color(0xFF1E1E1E);

  final List<Map<String, dynamic>> settingsOptions = [
    {"title": "Profile", "icon": Icons.person_outline},
    {"title": "Notifications", "icon": Icons.notifications_outlined},
    {"title": "Privacy", "icon": Icons.lock_outline},
    {"title": "Payment Methods", "icon": Icons.payment_outlined},
    {"title": "Language", "icon": Icons.language_outlined},
    {"title": "Dark Mode", "icon": Icons.dark_mode_outlined},
    {"title": "Help & Support", "icon": Icons.help_outline},
    {"title": "About", "icon": Icons.info_outline},
    {"title": "Delete Account", "icon": Icons.delete_outline},
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: isDarkModeGlobal ? darkBg : lightBg,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primaryGold, secondaryGold]),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryGold.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.workspace_premium, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFD4B595), Color(0xFFB69B7C), Color(0xFF8B6914)],
              ).createShader(bounds),
              child: const Text("ROYAL MART", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
            ),
          ],
        ),
        backgroundColor: isDarkModeGlobal ? darkCard : Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: isDarkModeGlobal ? Colors.white : darkBrown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(isTablet ? 24 : 16),
        itemCount: settingsOptions.length,
        itemBuilder: (context, index) {
          final option = settingsOptions[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDarkModeGlobal ? darkCard : Colors.white,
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDarkModeGlobal ? Colors.grey[800] : cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(option["icon"], color: primaryGold, size: isTablet ? 28 : 24),
              ),
              title: Text(option["title"], style: TextStyle(fontWeight: FontWeight.w600, fontSize: isTablet ? 18 : 16, color: isDarkModeGlobal ? Colors.white : darkBrown)),
              trailing: Icon(Icons.arrow_forward_ios, size: isTablet ? 18 : 16, color: primaryGold),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingDetailPage(
                      title: option["title"],
                      primaryGold: primaryGold,
                      secondaryGold: secondaryGold,
                      darkBrown: darkBrown,
                      lightBg: lightBg,
                      cream: cream,
                      darkBg: darkBg,
                      darkCard: darkCard,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class SettingDetailPage extends StatefulWidget {
  final String title;
  final Color primaryGold;
  final Color secondaryGold;
  final Color darkBrown;
  final Color lightBg;
  final Color cream;
  final Color darkBg;
  final Color darkCard;

  const SettingDetailPage({
    super.key,
    required this.title,
    required this.primaryGold,
    required this.secondaryGold,
    required this.darkBrown,
    required this.lightBg,
    required this.cream,
    required this.darkBg,
    required this.darkCard,
  });

  @override
  State<SettingDetailPage> createState() => _SettingDetailPageState();
}

class _SettingDetailPageState extends State<SettingDetailPage> {
  bool notifications = true;
  bool privateAccount = false;
  bool twoFactorAuth = false;
  String language = "English";
  List<String> languages = ["English", "Tamil", "Sinhala", "Urdu"];
  
  String? _selectedAvatarType;
  int? _selectedIndex;
  final TextEditingController name = TextEditingController();
  final TextEditingController email = TextEditingController();
  List<Map<String, String>> cards = [];
  
  final List<Color> avatarColors = [
    const Color(0xFFB69B7C), Colors.blue, Colors.green, Colors.orange,
    Colors.purple, Colors.red, Colors.teal, Colors.pink,
  ];
  
  final List<IconData> avatarIcons = [
    Icons.person, Icons.face, Icons.face_2, Icons.face_3,
    Icons.face_4, Icons.face_5, Icons.face_6, Icons.emoji_emotions,
  ];

  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDarkModeGlobal ? widget.darkCard : Colors.white,
          title: Text("Profile Picture", style: TextStyle(color: widget.darkBrown, fontWeight: FontWeight.w600)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.color_lens, color: widget.primaryGold),
                title: Text("Choose Avatar Color", style: TextStyle(color: widget.darkBrown)),
                onTap: () {
                  Navigator.pop(context);
                  _showColorPickerDialog();
                },
              ),
              ListTile(
                leading: Icon(Icons.emoji_emotions, color: widget.primaryGold),
                title: Text("Choose Default Avatar", style: TextStyle(color: widget.darkBrown)),
                onTap: () {
                  Navigator.pop(context);
                  _showAvatarPickerDialog();
                },
              ),
              if (_selectedAvatarType != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text("Remove Photo", style: TextStyle(color: Colors.red)),
                  onTap: () {
                    setState(() {
                      _selectedAvatarType = null;
                      _selectedIndex = null;
                    });
                    Navigator.pop(context);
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
          backgroundColor: isDarkModeGlobal ? widget.darkCard : Colors.white,
          title: Text("Choose Avatar Color", style: TextStyle(color: widget.darkBrown, fontWeight: FontWeight.w600)),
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
                  onTap: () {
                    setState(() {
                      _selectedAvatarType = "color";
                      _selectedIndex = index;
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: avatarColors[index],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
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
          backgroundColor: isDarkModeGlobal ? widget.darkCard : Colors.white,
          title: Text("Choose Avatar", style: TextStyle(color: widget.darkBrown, fontWeight: FontWeight.w600)),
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
                  onTap: () {
                    setState(() {
                      _selectedAvatarType = "avatar";
                      _selectedIndex = index;
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: widget.cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: widget.primaryGold, width: 3),
                    ),
                    child: Center(child: Icon(avatarIcons[index], color: widget.primaryGold, size: 40)),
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
        backgroundColor: widget.cream,
        child: Icon(avatarIcons[_selectedIndex! % avatarIcons.length], size: isTablet ? 50 : 40, color: widget.primaryGold),
      );
    } else {
      return CircleAvatar(
        radius: isTablet ? 60 : 50,
        backgroundColor: widget.cream,
        child: Icon(Icons.person_outline, size: isTablet ? 50 : 40, color: widget.primaryGold),
      );
    }
  }

  void _showAddCardDialog(bool isTablet) {
    TextEditingController cardNumController = TextEditingController();
    TextEditingController cardNameController = TextEditingController();
    TextEditingController expiryController = TextEditingController();
    TextEditingController cvvController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDarkModeGlobal ? widget.darkCard : Colors.white,
          title: Text("Add Card", style: TextStyle(color: widget.darkBrown, fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: isTablet ? 450 : 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [widget.primaryGold, widget.secondaryGold]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.credit_card, color: Colors.white),
                      SizedBox(width: 10),
                      Text("ROYAL MART", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: cardNumController,
                  style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
                  decoration: InputDecoration(
                    labelText: "Card Number",
                    labelStyle: TextStyle(color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
                    prefixIcon: Icon(Icons.credit_card, color: widget.primaryGold),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cardNameController,
                  style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
                  decoration: InputDecoration(
                    labelText: "Card Holder Name",
                    labelStyle: TextStyle(color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
                    prefixIcon: Icon(Icons.person_outline, color: widget.primaryGold),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: expiryController,
                        style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
                        decoration: InputDecoration(
                          labelText: "Expiry (MM/YY)",
                          labelStyle: TextStyle(color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
                          prefixIcon: Icon(Icons.calendar_today, color: widget.primaryGold),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: cvvController,
                        style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
                        decoration: InputDecoration(
                          labelText: "CVV",
                          labelStyle: TextStyle(color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
                          prefixIcon: Icon(Icons.lock_outline, color: widget.primaryGold),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        obscureText: true,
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
              onPressed: () {
                if (cardNumController.text.isNotEmpty) {
                  setState(() {
                    cards.add({
                      "number": cardNumController.text,
                      "name": cardNameController.text,
                      "expiry": expiryController.text,
                    });
                  });
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: widget.primaryGold),
              child: const Text("Add Card"),
            ),
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: isDarkModeGlobal ? widget.darkBg : widget.lightBg,
      appBar: AppBar(
        title: Text(widget.title.toUpperCase(), 
          style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        backgroundColor: isDarkModeGlobal ? widget.darkCard : Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(  // FIXED: Added SingleChildScrollView to prevent overflow
        padding: EdgeInsets.all(isTablet ? 24 : 20),
        child: buildContent(isTablet),
      ),
    );
  }

  Widget buildContent(bool isTablet) {
    switch (widget.title) {
      case "Profile":
        return Container(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          decoration: BoxDecoration(
            color: isDarkModeGlobal ? widget.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: _showImagePickerDialog,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [widget.primaryGold, widget.secondaryGold]),
                        shape: BoxShape.circle,
                      ),
                      child: _buildProfileAvatar(isTablet),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(color: widget.primaryGold, shape: BoxShape.circle),
                        child: const Icon(Icons.edit, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: name,
                style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
                decoration: InputDecoration(
                  labelText: "Name",
                  labelStyle: TextStyle(color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
                  prefixIcon: Icon(Icons.person_outline, color: widget.primaryGold),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: email,
                style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
                decoration: InputDecoration(
                  labelText: "Email",
                  labelStyle: TextStyle(color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
                  prefixIcon: Icon(Icons.email_outlined, color: widget.primaryGold),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Profile Updated"), backgroundColor: Color(0xFFB69B7C)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryGold,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Save Changes"),
              ),
            ],
          ),
        );

      case "Notifications":
        return Container(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          decoration: BoxDecoration(
            color: isDarkModeGlobal ? widget.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SwitchListTile(
            title: Text("Push Notifications", style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown)),
            subtitle: Text("Receive updates about your orders", style: TextStyle(color: isDarkModeGlobal ? Colors.white70 : Colors.grey.shade600)),
            value: notifications,
            onChanged: (value) => setState(() => notifications = value),
            activeThumbColor: widget.primaryGold,
          ),
        );

      case "Privacy":
        return Container(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          decoration: BoxDecoration(
            color: isDarkModeGlobal ? widget.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text("Private Account", style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown)),
                value: privateAccount,
                onChanged: (value) => setState(() => privateAccount = value),
                activeThumbColor: widget.primaryGold,
              ),
              SwitchListTile(
                title: Text("Two Factor Authentication", style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown)),
                value: twoFactorAuth,
                onChanged: (value) => setState(() => twoFactorAuth = value),
                activeThumbColor: widget.primaryGold,
              ),
            ],
          ),
        );

      case "Payment Methods":
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            cards.isEmpty
                ? Center(child: Text("No payment methods added", style: TextStyle(color: isDarkModeGlobal ? Colors.white70 : Colors.grey.shade600)))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      final card = cards[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDarkModeGlobal ? widget.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: widget.cream, borderRadius: BorderRadius.circular(10)),
                              child: Icon(Icons.credit_card, color: widget.primaryGold),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("**** ${card["number"]!.substring(card["number"]!.length - 4)}",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: isDarkModeGlobal ? Colors.white : widget.darkBrown)),
                                  Text(card["name"]!, style: TextStyle(fontSize: 12, color: isDarkModeGlobal ? Colors.white70 : Colors.grey.shade600)),
                                  Text("Expires: ${card["expiry"]}", style: TextStyle(fontSize: 12, color: isDarkModeGlobal ? Colors.white70 : Colors.grey.shade600)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline, color: Colors.red.shade300),
                              onPressed: () => setState(() => cards.removeAt(index)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _showAddCardDialog(isTablet),
              icon: const Icon(Icons.add),
              label: const Text("Add Payment Method"),
              style: ElevatedButton.styleFrom(backgroundColor: widget.primaryGold),
            ),
          ],
        );

      case "Language":
        return Container(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          decoration: BoxDecoration(
            color: isDarkModeGlobal ? widget.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: language,
                dropdownColor: isDarkModeGlobal ? widget.darkCard : Colors.white,
                style: TextStyle(color: isDarkModeGlobal ? Colors.white : widget.darkBrown),
                decoration: InputDecoration(
                  labelText: "Select Language",
                  labelStyle: TextStyle(color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: languages.map((lang) => DropdownMenuItem(value: lang, child: Text(lang))).toList(),
                onChanged: (value) => setState(() => language = value!),
              ),
            ],
          ),
        );

      case "Dark Mode":
        return Container(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          decoration: BoxDecoration(
            color: isDarkModeGlobal ? widget.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SwitchListTile(
            title: Text("Dark Mode", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDarkModeGlobal ? Colors.white : widget.darkBrown)),
            subtitle: Text("Switch to dark theme", style: TextStyle(color: isDarkModeGlobal ? Colors.white70 : Colors.grey.shade600)),
            value: isDarkModeGlobal,
            onChanged: (value) {
              setState(() {
                isDarkModeGlobal = value;
              });
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            activeThumbColor: widget.primaryGold,
          ),
        );

      case "Help & Support":
        return Container(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          decoration: BoxDecoration(
            color: isDarkModeGlobal ? widget.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildContactItem(Icons.email_outlined, "Email", "support@royalmart.com", isTablet),
              const SizedBox(height: 16),
              _buildContactItem(Icons.phone_outlined, "Phone", "+94 74 155 4451", isTablet),
              const SizedBox(height: 16),
              _buildContactItem(Icons.chat_bubble_outline, "Live Chat", "Available 24/7", isTablet),
            ],
          ),
        );

      case "About":
        return Container(
          padding: EdgeInsets.all(isTablet ? 40 : 30),
          decoration: BoxDecoration(
            color: isDarkModeGlobal ? widget.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [widget.primaryGold, widget.secondaryGold]),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.workspace_premium, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 20),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFD4B595), Color(0xFFB69B7C), Color(0xFF8B6914)],
                ).createShader(bounds),
                child: const Text("ROYAL MART", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 10),
              Text("Version 2.0.0", style: TextStyle(color: isDarkModeGlobal ? Colors.white70 : Colors.grey.shade600)),
              const SizedBox(height: 20),
              Container(height: 2, width: 80, color: widget.cream),
              const SizedBox(height: 20),
              Text(
                "Premium Luxury Shopping App\n\nFeatures:\n• Wide range of products\n• Secure payment methods\n• Fast delivery\n• 24/7 Customer support\n\n© 2026 ROYAL MART. All rights reserved.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.5, color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown),
              ),
            ],
          ),
        );

      case "Delete Account":
        return Center(
          child: Container(
            padding: EdgeInsets.all(isTablet ? 30 : 20),
            decoration: BoxDecoration(
              color: isDarkModeGlobal ? widget.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.red.shade400, Colors.red.shade700]),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_rounded, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Text("Delete Account", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDarkModeGlobal ? Colors.white : widget.darkBrown)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text("This action is permanent and cannot be undone",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.red.shade400)),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDarkModeGlobal ? Colors.grey[800] : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildDeleteInfoRow(Icons.person_outline, "Personal data will be erased"),
                      const SizedBox(height: 8),
                      _buildDeleteInfoRow(Icons.history, "Order history will be lost"),
                      const SizedBox(height: 8),
                      _buildDeleteInfoRow(Icons.card_giftcard, "Coupons will be invalid"),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: widget.primaryGold),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text("Cancel"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Confirm Delete"),
                                content: const Text("Are you absolutely sure?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Account Deleted"), backgroundColor: Colors.red),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
                                    child: const Text("Yes, Delete"),
                                  ),
                                ],
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text("Delete"),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );

      default:
        return const Center(child: Text("No data available"));
    }
  }

  Widget _buildDeleteInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.red.shade400),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 13, color: isDarkModeGlobal ? Colors.white70 : widget.darkBrown)),
        ),
      ],
    );
  }

  Widget _buildContactItem(IconData icon, String title, String value, bool isTablet) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkModeGlobal ? Colors.grey[800] : widget.cream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: widget.primaryGold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 11, color: isDarkModeGlobal ? Colors.white70 : Colors.grey.shade600)),
                Text(value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDarkModeGlobal ? Colors.white : widget.darkBrown)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}