import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary branding
  static const Color primary = Color(0xFF1E88E5); // Trading Blue
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color accent = Color(0xFF00E676);

  // Financial status colors
  static const Color positive = Color(0xFF00C853); // Bullish Green
  static const Color positiveLight = Color(0x2200C853);
  static const Color negative = Color(0xFFD50000); // Bearish Red
  static const Color negativeLight = Color(0x22D50000);
  static const Color neutral = Color(0xFF9E9E9E);

  // Dark Theme surface & background
  static const Color darkBackground = Color(0xFF0E131F);
  static const Color darkSurface = Color(0xFF171E2E);
  static const Color darkSurfaceVariant = Color(0xFF212B3E);
  static const Color darkCard = Color(0xFF1C2536);
  static const Color darkDivider = Color(0xFF2A364F);

  // Light Theme surface & background
  static const Color lightBackground = Color(0xFFF4F6F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE2E8F0);

  // Text colors
  static const Color darkTextPrimary = Color(0xFFF0F4F8);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
}
