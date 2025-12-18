import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const TomatoDoctorApp());
}

class TomatoDoctorApp extends StatelessWidget {
  const TomatoDoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tomato Doctor',
      theme: ThemeData(
        // Professional Medical/Agri Color Scheme
        primaryColor: const Color(0xFF2E7D32), // Dark Green
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Soft White
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF2E7D32),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}