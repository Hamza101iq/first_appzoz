import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'core/constants/app_colors.dart';
import 'login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Elara',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: AppColors.white,
      ),
      // If a token is already in memory we go straight to the store.
      home: AuthService.token == null ? const LoginScreen() : const HomeScreen(),
    );
  }
}
