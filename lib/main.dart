import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'services/firebase_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }

  runApp(const RoyalMartApp());
}

class RoyalMartApp extends StatelessWidget {
  const RoyalMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => FirebaseService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "ROYAL MART",
        theme: ThemeData(
          primaryColor: const Color(0xFFB69B7C),
          primarySwatch: Colors.pink,
          scaffoldBackgroundColor: const Color(0xFFFAF6F1),

          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 2,
            centerTitle: true,
            iconTheme: IconThemeData(color: Color(0xFF2C1810)),
            titleTextStyle: TextStyle(
              color: Color(0xFF2C1810),
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB69B7C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: 0.5,
              ),
              elevation: 5,
            ),
          ),

          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            labelStyle: const TextStyle(color: Color(0xFF2C1810)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFFB69B7C), width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFFF5E6D3), width: 1),
            ),
            prefixIconColor: const Color(0xFFB69B7C),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),

          iconTheme: const IconThemeData(color: Color(0xFFB69B7C)),
        ),
        // ✅ Fixed: SplashScreen as home first
        home: const SplashScreen(),
      ),
    );
  }
}