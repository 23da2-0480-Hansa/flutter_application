import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController fullName = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();
  
  bool agreeToTerms = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  
  // Profile image
  String? _selectedAvatarType;
  int? _selectedIndex;
  
  // Slideshow background images
  final List<String> backgroundImages = [
    "https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?w=1200",
    "https://images.unsplash.com/photo-1483985988355-763728e1935b?w=1200",
    "https://images.unsplash.com/photo-1472851294608-062f824d29cc?w=1200",
    "https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=1200",
  ];
  
  int _currentImageIndex = 0;
  late PageController _pageController;

  // Luxury color scheme
  final Color primaryGold = const Color(0xFFB69B7C);
  final Color secondaryGold = const Color(0xFFD4B595);
  final Color darkBrown = const Color(0xFF2C1810);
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
    _pageController = PageController();
    _startSlideshow();
  }

  void _startSlideshow() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _currentImageIndex = (_currentImageIndex + 1) % backgroundImages.length;
          _pageController.animateToPage(
            _currentImageIndex,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        });
        _startSlideshow();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    fullName.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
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
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: primaryGold),
                onTap: () {
                  Navigator.pop(context);
                  _showColorPickerDialog();
                },
              ),
              ListTile(
                leading: Icon(Icons.emoji_emotions, color: primaryGold),
                title: Text("Choose Default Avatar", style: TextStyle(color: darkBrown)),
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: primaryGold),
                onTap: () {
                  Navigator.pop(context);
                  _showAvatarPickerDialog();
                },
              ),
              if (_selectedAvatarType != null) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text("Remove Photo", style: TextStyle(color: Colors.red)),
                  onTap: () {
                    setState(() {
                      _selectedAvatarType = null;
                      _selectedIndex = null;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Profile picture removed")),
                    );
                  },
                ),
              ],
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
                  onTap: () {
                    setState(() {
                      _selectedAvatarType = "color";
                      _selectedIndex = index;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Avatar color updated!")),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: avatarColors[index],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3))],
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
                  onTap: () {
                    setState(() {
                      _selectedAvatarType = "avatar";
                      _selectedIndex = index;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Avatar updated!")),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryGold, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3))],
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
        radius: isTablet ? 55 : 45,
        backgroundColor: avatarColors[_selectedIndex! % avatarColors.length],
        child: Icon(Icons.person, size: isTablet ? 45 : 35, color: Colors.white),
      );
    } else if (_selectedAvatarType == "avatar" && _selectedIndex != null) {
      return CircleAvatar(
        radius: isTablet ? 55 : 45,
        backgroundColor: cream,
        child: Icon(avatarIcons[_selectedIndex! % avatarIcons.length], size: isTablet ? 45 : 35, color: primaryGold),
      );
    } else {
      return CircleAvatar(
        radius: isTablet ? 55 : 45,
        backgroundColor: cream,
        child: Icon(Icons.person_add_outlined, size: isTablet ? 45 : 35, color: primaryGold),
      );
    }
  }

  Future<void> _registerWithFirebase() async {
    // Validation
    if (fullName.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your full name")),
      );
      return;
    }
    
    if (email.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your email")),
      );
      return;
    }
    
    if (password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your password")),
      );
      return;
    }
    
    if (password.text != confirmPassword.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }
    
    if (password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password must be at least 6 characters")),
      );
      return;
    }
    
    if (!agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please agree to Terms & Conditions")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // Register with Firebase
      await authService.registerWithEmailAndPassword(
        email.text.trim(),
        password.text.trim(),
        fullName.text.trim(),
      );

      if (mounted) {
        // Show success dialog
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration failed: ${e.toString().replaceFirst('Exception: ', '')}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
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

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: primaryGold.withOpacity(0.5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: primaryGold, width: 2),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 60,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Registration Successful!",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Welcome to ROYAL MART",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryGold.withOpacity(0.3), width: 1),
                  ),
                  child: Text(
                    email.text.trim(),
                    style: TextStyle(
                      fontSize: 14,
                      color: primaryGold,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGold,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      "GO TO LOGIN",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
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

    return Scaffold(
      body: Stack(
        children: [
          // Slideshow Background Images
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentImageIndex = index),
            itemCount: backgroundImages.length,
            itemBuilder: (context, index) => Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(backgroundImages[index]),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.5)],
                  ),
                ),
              ),
            ),
          ),
          
          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB69B7C)),
                ),
              ),
            ),
          
          // Main Content - Frosted Glass Effect
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 30 : 20),
                child: Column(
                  children: [
                    SizedBox(height: isTablet ? 10 : 5),

                    // Profile Picture
                    GestureDetector(
                      onTap: _showImagePickerDialog,
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [primaryGold, secondaryGold]),
                              shape: BoxShape.circle,
                            ),
                            child: _buildProfileAvatar(isTablet),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: primaryGold,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: Icon(Icons.edit, size: isTablet ? 16 : 14, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: _showImagePickerDialog,
                      child: Text(
                        _selectedAvatarType == null ? "Add Profile Picture" : "Change Picture",
                        style: TextStyle(fontSize: isTablet ? 13 : 11, color: primaryGold),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Title
                    Text(
                      "CREATE ACCOUNT",
                      style: TextStyle(
                        fontSize: isTablet ? 28 : 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                        shadows: [Shadow(blurRadius: 10, color: Colors.black.withOpacity(0.3), offset: const Offset(2, 2))],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Join us for luxury shopping",
                      style: TextStyle(fontSize: isTablet ? 16 : 14, color: Colors.white.withOpacity(0.9)),
                    ),

                    SizedBox(height: isTablet ? 30 : 25),

                    // Register Card - Frosted Glass
                    Container(
                      padding: EdgeInsets.all(isTablet ? 25 : 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: primaryGold.withOpacity(0.5), width: 1.5),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))],
                      ),
                      child: Column(
                        children: [
                          // Full Name Field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: primaryGold, width: 1.5),
                            ),
                            child: TextField(
                              controller: fullName,
                              decoration: const InputDecoration(
                                hintText: "Enter your full name",
                                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                                prefixIcon: Icon(Icons.person_outline),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.all(16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Email Field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: primaryGold, width: 1.5),
                            ),
                            child: TextField(
                              controller: email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: "Enter your email address",
                                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                                prefixIcon: Icon(Icons.email_outlined),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.all(16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Password Field with Show/Hide
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: primaryGold, width: 1.5),
                            ),
                            child: TextField(
                              controller: password,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                hintText: "Enter your password",
                                hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                    color: primaryGold,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Confirm Password Field with Show/Hide
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: primaryGold, width: 1.5),
                            ),
                            child: TextField(
                              controller: confirmPassword,
                              obscureText: _obscureConfirmPassword,
                              decoration: InputDecoration(
                                hintText: "Confirm your password",
                                hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                                    color: primaryGold,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirmPassword = !_obscureConfirmPassword;
                                    });
                                  },
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Terms & Conditions
                          Row(
                            children: [
                              Checkbox(
                                value: agreeToTerms,
                                onChanged: (value) => setState(() => agreeToTerms = value ?? false),
                                activeColor: primaryGold,
                                checkColor: Colors.white,
                              ),
                              Expanded(
                                child: Text(
                                  "I agree to the Terms & Conditions",
                                  style: TextStyle(fontSize: isTablet ? 13 : 11, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Register Button
                          SizedBox(
                            width: double.infinity,
                            height: isTablet ? 55 : 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _registerWithFirebase,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGold,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : Text("REGISTER", style: TextStyle(fontSize: isTablet ? 16 : 14, fontWeight: FontWeight.w600, letterSpacing: 1)),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Back to Login
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Already have an account? ", style: TextStyle(fontSize: isTablet ? 14 : 12, color: Colors.white70)),
                              GestureDetector(
                                onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                                child: Text("LOGIN", style: TextStyle(fontSize: isTablet ? 14 : 12, color: primaryGold, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    Text("Secure Registration • 24/7 Support", style: TextStyle(fontSize: isTablet ? 12 : 10, color: Colors.white.withOpacity(0.7))),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          
          // Image Indicators
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                backgroundImages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: _currentImageIndex == index ? 12 : 8,
                  height: _currentImageIndex == index ? 12 : 8,
                  decoration: BoxDecoration(
                    color: _currentImageIndex == index ? primaryGold : Colors.white.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}