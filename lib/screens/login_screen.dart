import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'register_screen.dart';
import 'home_screen.dart';
import 'forgot_password_screen.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  
  // Profile image
  String? _selectedAvatarType;
  int? _selectedIndex;
  
  // Loading and password visibility
  bool _isLoading = false;
  bool _obscurePassword = true;
  
  // Animation for logo
  late AnimationController _logoAnimationController;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  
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
    
    // Logo animation
    _logoAnimationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.elasticOut),
    );
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.easeIn),
    );
    _logoAnimationController.forward();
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
    _logoAnimationController.dispose();
    email.dispose();
    password.dispose();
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
        child: Icon(Icons.person_outline, size: isTablet ? 45 : 35, color: primaryGold),
      );
    }
  }

  Future<void> _loginWithFirebase(BuildContext context, bool isTablet) async {
    if (email.text.isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // Sign in with Firebase
      await authService.signInWithEmailAndPassword(
        email.text.trim(),
        password.text.trim(),
      );

      if (mounted) {
        // Show success dialog
        _showSuccessDialog(context, isTablet);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: ${e.toString().replaceFirst('Exception: ', '')}'),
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

  void _showSuccessDialog(BuildContext context, bool isTablet) {
    String userEmail = email.text.trim();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: isTablet ? 400 : 320,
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
                    color: Colors.white.withOpacity(0.90),
                    shape: BoxShape.circle,
                    border: Border.all(color: primaryGold, width: 3),
                  ),
                  child: _selectedAvatarType == "color" && _selectedIndex != null
                      ? CircleAvatar(
                          radius: isTablet ? 40 : 30,
                          backgroundColor: avatarColors[_selectedIndex! % avatarColors.length],
                          child: Icon(Icons.person, size: isTablet ? 40 : 30, color: Colors.white),
                        )
                      : _selectedAvatarType == "avatar" && _selectedIndex != null
                          ? CircleAvatar(
                              radius: isTablet ? 40 : 30,
                              backgroundColor: cream,
                              child: Icon(avatarIcons[_selectedIndex! % avatarIcons.length], size: isTablet ? 40 : 30, color: primaryGold),
                            )
                          : CircleAvatar(
                              radius: isTablet ? 40 : 30,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              child: Icon(Icons.check_circle, size: isTablet ? 40 : 30, color: primaryGold),
                            ),
                ),
                const SizedBox(height: 20),
                
                Text(
                  "Login Successful!",
                  style: TextStyle(
                    fontSize: isTablet ? 22 : 20,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 255, 255, 255),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                
                Text(
                  "Welcome back to ROYAL MART",
                  style: TextStyle(
                    fontSize: isTablet ? 14 : 12,
                    color: const Color.fromARGB(179, 255, 255, 255),
                  ),
                ),
                const SizedBox(height: 15),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.90),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryGold.withOpacity(0.70), width: 1),
                  ),
                  child: Text(
                    userEmail,
                    style: TextStyle(
                      fontSize: isTablet ? 14 : 12,
                      color: primaryGold,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                SizedBox(
                  width: double.infinity,
                  height: isTablet ? 50 : 45,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGold,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      "CONTINUE",
                      style: TextStyle(
                        fontSize: isTablet ? 14 : 12,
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
                    SizedBox(height: isTablet ? 20 : 15),

                    // Animated Logo with Crown
                    FadeTransition(
                      opacity: _logoFadeAnimation,
                      child: ScaleTransition(
                        scale: _logoScaleAnimation,
                        child: Column(
                          children: [
                            // Crown Icon with Gradient
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFD4B595), Color(0xFFB69B7C), Color(0xFF8B6914)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.workspace_premium,
                                size: 45,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // 3D ROYAL MART Text with LinearGradient
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                // Deep Shadow
                                Text(
                                  "ROYAL MART",
                                  style: TextStyle(
                                    fontSize: isTablet ? 42 : 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black.withOpacity(0.4),
                                    letterSpacing: 4,
                                  ),
                                ),
                                // Offset Shadow for Depth
                                Padding(
                                  padding: const EdgeInsets.only(left: 2, top: 2),
                                  child: Text(
                                    "ROYAL MART",
                                    style: TextStyle(
                                      fontSize: isTablet ? 42 : 32,
                                      fontWeight: FontWeight.bold,
                                      color: darkBrown,
                                      letterSpacing: 4,
                                    ),
                                  ),
                                ),
                                // Main LinearGradient Text
                                ShaderMask(
                                  shaderCallback: (bounds) => const LinearGradient(
                                    colors: [
                                      Color(0xFFD4B595),
                                      Color(0xFFB69B7C),
                                      Color(0xFF8B6914),
                                      Colors.white,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds),
                                  child: Text(
                                    "ROYAL MART",
                                    style: TextStyle(
                                      fontSize: isTablet ? 42 : 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Premium Luxury Shopping",
                      style: TextStyle(fontSize: isTablet ? 16 : 14, color: Colors.white.withOpacity(0.9), letterSpacing: 1),
                    ),

                    SizedBox(height: isTablet ? 40 : 30),

                    // Login Card - Frosted Glass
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

                          const SizedBox(height: 15),

                          Text("Welcome Back", style: TextStyle(fontSize: isTablet ? 22 : 20, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text("Login to your account", style: TextStyle(fontSize: isTablet ? 14 : 12, color: Colors.white70)),

                          const SizedBox(height: 25),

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

                          const SizedBox(height: 10),

                          // Forgot Password Only (Removed Remember Me)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                                child: Text("Forgot Password?", style: TextStyle(color: primaryGold)),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            height: isTablet ? 55 : 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : () => _loginWithFirebase(context, isTablet),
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
                                  : Text("LOG IN", style: TextStyle(fontSize: isTablet ? 16 : 14, fontWeight: FontWeight.w600, letterSpacing: 1)),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Register Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Don't have an account? ", style: TextStyle(fontSize: isTablet ? 14 : 12, color: Colors.white70)),
                              GestureDetector(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                                child: Text("CREATE ACCOUNT", style: TextStyle(fontSize: isTablet ? 14 : 12, color: primaryGold, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Footer Text
                    Text("Secure Login • 24/7 Support", style: TextStyle(fontSize: isTablet ? 12 : 10, color: Colors.white.withOpacity(0.7))),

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