import 'package:flutter/material.dart';
import 'package:pranikah/screens/auth/login/login_screen.dart';
import 'package:pranikah/screens/opening/opening_screen.dart';
import 'package:pranikah/screens/users/home/home_screen.dart';
import 'package:pranikah/utils/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Antrean',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const OpeningScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home-screen': (context) => const HomeScreen(),
      },
    );
  }
}
