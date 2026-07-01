import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core Theme Colors
  static const Color bg = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF141829);
  static const Color surfaceRaised = Color(0xFF1C2238);
  static const Color ink = Color(0xFFE8ECF4);
  static const Color muted = Color(0xFF6B7499);

  // Status Colors
  static const Color normal = Color(0xFF3B82F6);       // Electric Blue
  static const Color warning = Color(0xFFF59E0B);      // Amber
  static const Color critical = Color(0xFFEF4444);     // Red
  static const Color criticalGlow = Color(0x40EF4444); // Red 25% opacity
  static const Color online = Color(0xFF10B981);       // Emerald Green
  static const Color offline = Color(0xFF6B7499);      // Muted Blue-Gray

  // UI Element Helpers
  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'WARNING':
        return warning;
      case 'CRITICAL':
        return critical;
      case 'NORMAL':
      default:
        return normal;
    }
  }

  static Color getStatusBgTint(String status) {
    switch (status.toUpperCase()) {
      case 'WARNING':
        return const Color(0x1AF59E0B); // Amber 10%
      case 'CRITICAL':
        return const Color(0x22EF4444); // Red 13%
      case 'NORMAL':
      default:
        return const Color(0x1A3B82F6); // Blue 10%
    }
  }
}
