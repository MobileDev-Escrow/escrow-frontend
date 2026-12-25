import 'package:flutter/material.dart';

/// Palette pulled straight off the low-fi frames: charcoal actions,
/// flat grey fills, white cards, no shadows beyond a hairline.
class AppColors {
  static const ink = Color(0xFF3A3A3A);
  static const inkSoft = Color(0xFF6E6E6E);
  static const placeholder = Color(0xFF9E9E9E);
  static const line = Color(0xFFE4E4E4);
  static const fill = Color(0xFFEFEFEF);
  static const card = Color(0xFFF5F5F5);
  static const chipDark = Color(0xFF3A3A3A);
  static const chipMid = Color(0xFF9C9C9C);
  static const chipLight = Color(0xFFD9D9D9);
  static const blue = Color(0xFF2F80ED);
  static const danger = Color(0xFFD64545);
  static const success = Color(0xFF3F9A5C);
  static const white = Colors.white;
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.ink,
        surface: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.white,
      fontFamily: 'Roboto',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.fill,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.2),
        ),
        hintStyle: const TextStyle(color: AppColors.placeholder, fontSize: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 14),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Radius constants shared by every component.
class AppRadius {
  static const field = 10.0;
  static const card = 12.0;
  static const button = 10.0;
  static const chip = 999.0;
}
