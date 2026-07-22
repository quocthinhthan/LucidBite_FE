import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF0F9F6E);
  static const primaryDark = Color(0xFF077A53);
  static const primaryLight = Color(0xFF34D399);
  static const primarySoft = Color(0xFFEBF7F2);
  
  static const background = Color(0xFFF5F7F6);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF1F5F3);
  
  static const textPrimary = Color(0xFF1E293B);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);
  
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFFFBEB);
  
  static const danger = Color(0xFFEF4444);
  static const dangerSoft = Color(0xFFFEF2F2);
  
  static const info = Color(0xFF2563EB);
  static const infoSoft = Color(0xFFEFF6FF);
  
  static const border = Color(0xFFE2E8F0);
  static const borderSoft = Color(0xFFEDF2F0);

  // Nutrition Card Icon Tints from Reference
  static const energyOrange = Color(0xFFFF6B00);
  static const sugarPink = Color(0xFFEC4899);
  static const sodiumTeal = Color(0xFF0EA5E9);
  static const proteinGreen = Color(0xFF10B981);
  static const fatGold = Color(0xFFEAB308);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF0F9F6E), Color(0xFF077A53)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const heroGradient = LinearGradient(
    colors: [Color(0xFF0F9F6E), Color(0xFF077A53)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Shadows
  static const softShadow = [
    BoxShadow(
      color: Color(0x0C000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const mediumShadow = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const glowShadow = [
    BoxShadow(
      color: Color(0x330F9F6E),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}
