import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color accent = Color(0xFFE29334);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color error = Color(0xFFD32F2F);

  static const Color primary = Color(0xFF234B36);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE8F0EB);
  static const Color onPrimaryContainer = Color(0xFF153324);

  static const Color surface = Color(0xFFFBFBFA);
  static const Color onSurface = Color(0xFF1E201E);
  static const Color surfaceContainerLow = Color(0xFFF4F4F1);
  static const Color surfaceContainer = Color(0xFFEDEDE8);
  static const Color surfaceContainerHigh = Color(0xFFE4E4DD);

  static const Color outline = Color(0xFF575C57);
  static const Color outlineVariant = Color(0xFFC3C7C2);
}

class AppTheme {
  static ThemeData light() {
    final baseText = GoogleFonts.instrumentSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        error: AppColors.error,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
      ),
      textTheme: baseText.copyWith(
        headlineMedium: GoogleFonts.alata(
          fontSize: 20,
          height: 28 / 20,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        headlineSmall: GoogleFonts.alata(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        bodyLarge: GoogleFonts.instrumentSans(
          fontSize: 18,
          height: 28 / 18,
          color: AppColors.onSurface,
        ),
        bodyMedium: GoogleFonts.instrumentSans(
          fontSize: 15,
          height: 22 / 15,
          color: AppColors.onSurface,
        ),
        bodySmall: GoogleFonts.instrumentSans(
          fontSize: 13,
          height: 18 / 13,
          color: AppColors.outline,
        ),
        labelLarge: GoogleFonts.instrumentSans(
          fontSize: 15,
          height: 20 / 15,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        labelMedium: GoogleFonts.instrumentSans(
          fontSize: 13,
          height: 18 / 13,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        labelSmall: GoogleFonts.instrumentSans(
          fontSize: 11,
          height: 16 / 11,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
      ),
    );
  }
}
