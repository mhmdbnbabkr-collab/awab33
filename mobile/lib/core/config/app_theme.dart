import 'package:flutter/material.dart';

/// NEXUS Messenger Design System tokens (Navy Blue, Deep Blue, Cyan).
class NexusColors {
  NexusColors._();

  static const navyBlue = Color(0xFF0B1B3B);
  static const deepBlue = Color(0xFF102A56);
  static const royalBlue = Color(0xFF1D4E89);
  static const cyan = Color(0xFF06B6D4);
  static const cyanSoft = Color(0xFF22D3EE);

  static const lightBackground = Color(0xFFF4F7FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFDCE4EF);

  static const darkBackground = Color(0xFF071124);
  static const darkSurface = Color(0xFF0F1F3D);
  static const darkBorder = Color(0xFF1E3560);

  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
}

class NexusTheme {
  NexusTheme._();

  static ThemeData get lightTheme {
    const scheme = ColorScheme.light(
      primary: NexusColors.navyBlue,
      secondary: NexusColors.cyan,
      surface: NexusColors.lightSurface,
      error: NexusColors.danger,
      onPrimary: Colors.white,
      onSecondary: NexusColors.navyBlue,
      onSurface: NexusColors.navyBlue,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: NexusColors.lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: NexusColors.navyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: NexusColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: NexusColors.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NexusColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: NexusColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: NexusColors.cyan, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const scheme = ColorScheme.dark(
      primary: NexusColors.cyan,
      secondary: NexusColors.cyanSoft,
      surface: NexusColors.darkSurface,
      error: NexusColors.danger,
      onPrimary: NexusColors.navyBlue,
      onSecondary: NexusColors.navyBlue,
      onSurface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: NexusColors.darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: NexusColors.darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: NexusColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: NexusColors.darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NexusColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: NexusColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: NexusColors.cyan, width: 1.5),
        ),
      ),
    );
  }
}
