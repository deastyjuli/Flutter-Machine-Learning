import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFFFDF6EE);
  static const Color surfaceSoft = Color(0xFFF6EDE3);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color espresso = Color(0xFF3E2314);
  static const Color espressoMuted = Color(0xFF6E5648);
  static const Color borderTan = Color(0xFFE5D7C8);
  static const Color navPillBg = Color(0xFFE8D3BE);

  // Warna Kategori Kematangan
  static const Color unripeGreen = Color(0xFF718B28); // Tidak Matang
  static const Color halfRipeAmber = Color(0xFFE89624); // Setengah Matang
  static const Color ripeRed = Color(0xFFC83228); // Matang
}

class AppTheme {
  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.espresso,
        surface: AppColors.background,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: AppColors.espresso,
        displayColor: AppColors.espresso,
      ),
    );
  }
}
