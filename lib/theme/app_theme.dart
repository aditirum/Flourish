
import 'package:flutter/material.dart';


class FlourishColors {
  static const lavender = Color(0xFFDCD0F3);
  static const sageGreen = Color(0xFFD0EAD8);
  static const powderPink = Color(0xFFF8DCE6);
  static const ivory = Color(0xFFFFFBF5);
  static const plum = Color(0xFF51465F);
  static const peach = Color(0xFFFFE2D2);
  static const butterYellow = Color(0xFFFFF0BD);
  static const rose = Color(0xFFE7BFD4);
  static const white = Colors.white;
}


class FlourishTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: FlourishColors.ivory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: FlourishColors.lavender,
        primary: FlourishColors.plum,
        secondary: FlourishColors.sageGreen,
        surface: FlourishColors.ivory,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: FlourishColors.ivory,
        foregroundColor: FlourishColors.plum,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: FlourishColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FlourishColors.lavender,
          foregroundColor: FlourishColors.plum,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
