import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Deep Purple Family
  static const Color primaryDark = Color(0xFF4A148C); // Deep Purple 900
  static const Color primaryMedium = Color(0xFF6A1B9A); // Deep Purple 800
  static const Color primaryLight = Color(0xFF8E24AA); // Deep Purple 600
  
  // Secondary Colors - Teal/Aqua Family
  static const Color secondaryDark = Color(0xFF006064); // Cyan 900
  static const Color secondaryMedium = Color(0xFF00838F); // Cyan 800
  static const Color secondaryLight = Color(0xFF00ACC1); // Cyan 600
  
  // Accent Colors - Warm Coral/Pink Family
  static const Color accentCoral = Color(0xFFFF6B6B); // Coral pink
  static const Color accentPeach = Color(0xFFFFB347); // Peach
  static const Color accentMint = Color(0xFF4ECDC4); // Mint green
  
  // Status Colors - Bright and Clear
  static const Color success = Color(0xFF2ECC71); // Emerald green
  static const Color warning = Color(0xFFFFA726); // Orange
  static const Color error = Color(0xFFFF5252); // Bright red
  static const Color info = Color(0xFF29B6F6); // Light blue
  
  // Background Colors
  static const Color backgroundLight = Color(0xFFF8F0FF); // Light lavender
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1E1E1E);
  
  // Gradients
  static final LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryMedium, primaryLight],
  );
  
  static final LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryDark, secondaryMedium, secondaryLight],
  );
  
  static final LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentCoral, accentPeach],
  );
}
