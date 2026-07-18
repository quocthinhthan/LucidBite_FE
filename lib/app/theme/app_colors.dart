import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF10B981);
  static const primaryDark = Color(0xFF047857);
  static const primaryLight = Color(0xFF34D399);
  static const primarySoft = Color(0xFFECFDF5);
  
  static const background = Color(0xFFF6F9F7);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF1F5F3);
  
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);
  
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFFFBEB);
  
  static const danger = Color(0xFFEF4444);
  static const dangerSoft = Color(0xFFFEF2F2);
  
  static const info = Color(0xFF3B82F6);
  static const infoSoft = Color(0xFFEFF6FF);
  
  static const border = Color(0xFFE2E8F0);
  static const borderSoft = Color(0xFFF1F5F9);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const heroGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF047857)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const cardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFF8FAFC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const glassGradient = LinearGradient(
    colors: [Color(0xCCFFFFFF), Color(0x99FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows
  static const softShadow = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const mediumShadow = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  static const glowShadow = [
    BoxShadow(
      color: Color(0x3310B981),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}

