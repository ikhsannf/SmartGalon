import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme;
    
    // Tighter type scale for product UI (approx 1.125 - 1.2 ratio)
    final textTheme = TextTheme(
      displayLarge: GoogleFonts.inter(
        textStyle: baseTextTheme.displayLarge?.copyWith(
          fontSize: 32.0,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
          letterSpacing: -0.02,
        ),
      ),
      headlineMedium: GoogleFonts.inter(
        textStyle: baseTextTheme.headlineMedium?.copyWith(
          fontSize: 24.0,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
          letterSpacing: -0.02,
        ),
      ),
      titleLarge: GoogleFonts.inter(
        textStyle: baseTextTheme.titleLarge?.copyWith(
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      bodyLarge: GoogleFonts.inter(
        textStyle: baseTextTheme.bodyLarge?.copyWith(
          fontSize: 14.0,
          fontWeight: FontWeight.normal,
          color: AppColors.ink,
          height: 1.4,
        ),
      ),
      bodyMedium: GoogleFonts.inter(
        textStyle: baseTextTheme.bodyMedium?.copyWith(
          fontSize: 13.0,
          fontWeight: FontWeight.normal,
          color: AppColors.muted,
          height: 1.4,
        ),
      ),
      labelLarge: GoogleFonts.inter(
        textStyle: baseTextTheme.labelLarge?.copyWith(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
          letterSpacing: 0.5,
        ),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        primary: AppColors.normal,
        secondary: AppColors.muted,
        error: AppColors.critical,
      ),
      textTheme: textTheme,
      
      // Card Styling (Max 12px border radius per product guidelines)
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      
      // Button Theme (Max 8px border radius for interactive elements)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.normal,
          foregroundColor: AppColors.ink,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.muted, width: 1),
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Text Field Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceRaised,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: AppColors.normal, width: 1),
        ),
        labelStyle: GoogleFonts.inter(color: AppColors.muted, fontSize: 13),
        floatingLabelStyle: GoogleFonts.inter(color: AppColors.normal),
        hintStyle: GoogleFonts.inter(color: AppColors.muted, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      
      // Switch / Toggle Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.normal;
          return AppColors.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.normal.withValues(alpha: 0.3);
          return AppColors.surfaceRaised;
        }),
      ),
    );
  }
}
