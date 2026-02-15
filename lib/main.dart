import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

// Import Screens
import 'package:mobilekakkak/screens/onboarding.dart';
import 'package:mobilekakkak/screens/login_screen.dart';
import 'package:mobilekakkak/screens/signup_screen.dart';
import 'package:mobilekakkak/screens/navmenu.dart';

bool? seen;

void main() async {
  // ต้อง ensureInitialized ก่อน
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Check if user has seen onboarding
  final prefs = await SharedPreferences.getInstance();
  seen = prefs.getBool('seen') ?? false;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home Dashboard',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF2F2F7),
      ),
      debugShowCheckedModeBanner: false,

      // กำหนด initialRoute ตาม seen status
      initialRoute: _getInitialRoute(),

      // กำหนด routes ทั้งหมด
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => LoginScreen(
          onGoToSignup: () {
            Navigator.pushReplacementNamed(context, '/signup');
          },
        ),
        '/signup': (context) => SignupScreen(
          onGoToLogin: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
        '/home': (context) => const NavigationMenu(),
      },

      // Fallback สำหรับ route ที่ไม่มี
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        );
      },
    );
  }

  // ฟังก์ชันกำหนด initial route
  String _getInitialRoute() {
    // ถ้ายังไม่เคยเห็น onboarding → ไป onboarding
    if (seen == false) {
      return '/onboarding';
    }

    // ถ้าเคยเห็น onboarding แล้ว ตรวจสอบว่า login อยู่หรือเปล่า
    final user = FirebaseAuth.instance.currentUser;

    // ถ้า login อยู่ → ไป home
    if (user != null) {
      return '/home';
    }

    // ถ้ายังไม่ login → ไป login
    return '/login';
  }
}
