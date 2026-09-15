import 'package:flutter/material.dart';

class ElderlyTheme {
  // Color Palette specifically tailored for cognitive comfort and high legibility
  static const Color background = Color(0xFFF8F9FA); // Warm Off-White Cream
  static const Color surface = Color(0xFFFFFFFF);    // Pure White Card Fill
  static const Color primary = Color(0xFF1E56A0);    // Deep Royal Comfort Blue
  static const Color primaryLight = Color(0xFFD6E4F0);
  static const Color success = Color(0xFF1B9C85);    // Soothing Forest Emerald
  static const Color successLight = Color(0xFFE8F6F3);
  static const Color warning = Color(0xFFD87D4A);    // Warm Amber Ochre
  static const Color warningLight = Color(0xFFFDF2E9);
  static const Color textPrimary = Color(0xFF1A1A1A);// High contrast Slate (> 7:1)
  static const Color textSecondary = Color(0xFF4A4A4A);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Minimum touch target sizes for elderly fingers (tremor-friendly)
  static const double minTouchTarget = 64.0;
  static const double largeTouchTarget = 76.0;
  static const double cardBorderRadius = 24.0;

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: success,
        surface: surface,
        error: const Color(0xFFC0392B),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 34.0,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          height: 1.3,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          fontSize: 28.0,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          height: 1.3,
        ),
        headlineLarge: TextStyle(
          fontSize: 24.0,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          height: 1.3,
        ),
        headlineMedium: TextStyle(
          fontSize: 22.0,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.35,
        ),
        titleLarge: TextStyle(
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.4,
        ),
        bodyLarge: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 16.0,
          fontWeight: FontWeight.normal,
          color: textSecondary,
          height: 1.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, minTouchTarget),
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardBorderRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardBorderRadius),
          side: const BorderSide(color: borderLight, width: 1.5),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
    );
  }
}
