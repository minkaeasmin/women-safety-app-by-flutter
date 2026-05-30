// lib/main.dart
// This is where the app starts

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'constants/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';

void main() async {
  // These two lines are required before using Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeHer',
      debugShowCheckedModeBanner: false, // remove debug banner
      theme: AppTheme.lightTheme,       // use our custom theme
      home: const AppWrapper(),
    );
  }
}

// AppWrapper decides which screen to show based on login state
// If logged in → HomeScreen
// If not logged in → LoginScreen
class AppWrapper extends StatelessWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Listen to Firebase auth state changes
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        // Still loading (checking if user is logged in)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // User IS logged in
        if (snapshot.hasData && snapshot.data != null) {
          return const HomeScreen();
        }

        // User is NOT logged in
        return const LoginScreen();
      },
    );
  }
}
