import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Modern Blue-Purple Gradient
  static const Color primary = Color(0xFF6366F1); // Indigo-500
  static const Color primaryLight = Color(0xFF818CF8); // Indigo-400
  static const Color primaryDark = Color(0xFF4338CA); // Indigo-700
  
  // Secondary Colors
  static const Color secondary = Color(0xFF8B5CF6); // Violet-500
  static const Color accent = Color(0xFF10B981); // Emerald-500
  static const Color accentLight = Color(0xFF34D399); // Emerald-400
  
  // Status Colors
  static const Color profit = Color(0xFF059669); // Emerald-600
  static const Color loss = Color(0xFFDC2626); // Red-600
  static const Color warning = Color(0xFFD97706); // Amber-600
  static const Color info = Color(0xFF2563EB); // Blue-600
  static const Color success = Color(0xFF16A34A); // Green-600
  static const Color error = Color(0xFFDC2626); // Red-600
  
  // Text Colors
  static const Color textPrimary = Color(0xFF111827); // Gray-900
  static const Color textSecondary = Color(0xFF6B7280); // Gray-500
  static const Color textTertiary = Color(0xFF9CA3AF); // Gray-400
  static const Color textDisabled = Color(0xFFD1D5DB); // Gray-300
  
  // Background Colors
  static const Color background = Color(0xFFF9FAFB); // Gray-50
  static const Color surface = Color(0xFFFFFFFF); // White
  static const Color surfaceVariant = Color(0xFFE5E7EB); // Gray-100
  
  // Asset Colors (for portfolio visualization)
  static const Color equity = Color(0xFF3B82F6); // Blue-500
  static const Color gold = Color(0xFFF59E0B); // Amber-500
  static const Color bonds = Color(0xFF8B5CF6); // Violet-500
  static const Color crypto = Color(0xFFEF4444); // Red-500
  static const Color realestate = Color(0xFF059669); // Emerald-600
  
  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000); // 10% opacity
  static const Color shadowMedium = Color(0x33000000); // 20% opacity
  static const Color shadowHeavy = Color(0x4D000000); // 30% opacity
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, Color(0xFFA855F7)], // Violet-500 to Purple-500
  );
  
  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [success, accent],
  );
  
  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warning, Color(0xFFF59E0B)], // Amber-600 to Amber-500
  );
  
  // Chart Colors
  static const List<Color> chartColors = [
    equity,
    gold,
    bonds,
    crypto,
    realestate,
    secondary,
    warning,
    success,
  ];
  
  // Glass Effect Colors
  static const Color glassWhite = Color(0x80FFFFFF); // 50% white
  static const Color glassDark = Color(0x80000000); // 50% black
}