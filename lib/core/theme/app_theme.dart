import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:laundry_ai/core/constants/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        tertiary: AppColors.primary,
        onSurface: AppColors.textMain,
      ),
      textTheme: GoogleFonts.dmSansTextTheme().copyWith(
        // ── Hero Display: Cormorant Garamond — elegant editorial serif
        //    The italic weight adds a botanical, luxurious character
        displayLarge: GoogleFonts.cormorantGaramond(
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
          color: AppColors.textMain,
          fontSize: 48,
          letterSpacing: -2.0,
          height: 1.0,
        ),
        displayMedium: GoogleFonts.cormorantGaramond(
          fontWeight: FontWeight.w600,
          color: AppColors.textMain,
          fontSize: 36,
          letterSpacing: -1.2,
          height: 1.08,
        ),
        // ── Section Titles: Bricolage Grotesque — distinctive grotesque
        displaySmall: GoogleFonts.bricolageGrotesque(
          fontWeight: FontWeight.w800,
          color: AppColors.textMain,
          fontSize: 26,
          letterSpacing: -0.6,
          height: 1.2,
        ),
        headlineMedium: GoogleFonts.bricolageGrotesque(
          fontWeight: FontWeight.w700,
          color: AppColors.textMain,
          fontSize: 20,
          letterSpacing: -0.4,
        ),
        headlineSmall: GoogleFonts.bricolageGrotesque(
          fontWeight: FontWeight.w700,
          color: AppColors.textMain,
          fontSize: 17,
          letterSpacing: -0.3,
        ),
        // ── UI Titles: DM Sans — clean, modern, premium
        titleLarge: GoogleFonts.dmSans(
          fontWeight: FontWeight.w700,
          color: AppColors.textMain,
          fontSize: 18,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.dmSans(
          fontWeight: FontWeight.w600,
          color: AppColors.textMain,
          fontSize: 15,
          letterSpacing: -0.2,
        ),
        // ── Body: DM Sans — highly readable, clean
        bodyLarge: GoogleFonts.dmSans(
          color: AppColors.textMain,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.55,
        ),
        bodyMedium: GoogleFonts.dmSans(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.65,
          letterSpacing: 0.1,
        ),
        bodySmall: GoogleFonts.dmSans(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        // ── Labels/Caps: Bricolage Grotesque — structural, authoritative
        labelLarge: GoogleFonts.bricolageGrotesque(
          fontWeight: FontWeight.w900,
          color: AppColors.textMain,
          letterSpacing: 2.5,
          fontSize: 11,
        ),
        labelMedium: GoogleFonts.bricolageGrotesque(
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 1.5,
          fontSize: 10,
        ),
        labelSmall: GoogleFonts.dmSans(
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
          letterSpacing: 1.0,
          fontSize: 9,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textMain),
        titleTextStyle: GoogleFonts.bricolageGrotesque(
          color: AppColors.textMain,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  static ThemeData get darkTheme => lightTheme;
}
