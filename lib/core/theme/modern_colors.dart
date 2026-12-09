import 'package:flutter/material.dart';

class ModernColors {
  // Primary colors
  static const Color primary =
      Color(0xFF2C5BB8); // Deep blue - main brand color
  static const Color primaryDark =
      Color(0xFF0F3B8F); // Darker blue for pressed states
  static const Color primaryLight =
      Color(0xFF4F7BE8); // Lighter blue for highlights

  // Accent colors
  static const Color accent =
      Color(0xFF10B981); // Emerald green - secondary brand color
  static const Color accentDark =
      Color(0xFF047857); // Darker green for pressed states
  static const Color accentLight =
      Color(0xFF34D399); // Lighter green for highlights

  // Secondary colors
  static const Color secondary =
      Color(0xFFF59E0B); // Amber - for warnings and highlights
  static const Color secondaryDark =
      Color(0xFFB45309); // Darker amber for pressed states
  static const Color secondaryLight =
      Color(0xFFFBBF24); // Lighter amber for highlights

  // Neutral colors
  static const Color background = Color(0xFF111827); // Dark background
  static const Color surface =
      Color(0xFF1F2937); // Slightly lighter surface color
  static const Color cardBackground =
      Color(0xFF374151); // Card background color

  // Text colors
  static const Color textPrimary =
      Color(0xFFF9FAFB); // Primary text - almost white
  static const Color textSecondary =
      Color(0xFFD1D5DB); // Secondary text - light gray
  static const Color textDisabled =
      Color(0xFF6B7280); // Disabled text - medium gray

  // Status colors
  static const Color success = Color(0xFF10B981); // Success - green
  static const Color error = Color(0xFFEF4444); // Error - red
  static const Color warning = Color(0xFFF59E0B); // Warning - amber
  static const Color info = Color(0xFF3B82F6); // Info - blue

  // Gradients
  static const List<Color> primaryGradient = [primary, primaryLight];
  static const List<Color> accentGradient = [accent, accentLight];
  static const List<Color> secondaryGradient = [secondary, secondaryLight];

  static const Color surfacePremium = Color(0xFF1C1F3B);
  static const Color surfaceIconCircle = Color(0xFF34428A);
  static const Color accentSecondary = Color(0xFF35C4CC);
  static const Color teal400 = Color(0xFF4FD1A5);
  static const Color amber400 = Color(0xFFF5C04A);
  static const Color dangerSurface = Color(0xFFEF4444);
  static const Color dangerOnSurface = Color(0xFFFCA5A5);
  static const Color iconAccent = Color(0xFFF5C04A);
  static const Color textOnBadge = Color(0xFF3A2A00);
  static const Color surfaceBadgeStart = Color(0xFFF7D477);
  static const Color surfaceBadgeEnd = Color(0xFFF5C04A);
  // Helper method to get color with opacity
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }
}
