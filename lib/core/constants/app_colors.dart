import 'package:flutter/material.dart';

/// App Color Constants
/// Consistent colors used throughout the application
class AppColors {
  // Primary Colors (Green Theme)
  static const Color primary = Color.fromARGB(255, 130, 160, 130);
  static const Color primaryDark = Color(0xFF4CAF50);
  static const Color primaryLight = Color(0xFF81C784);

  // Background Colors
  static const Color background = Colors.white;
  static const Color backgroundGrey = Color(0xFFF5F5F5);

  // Text Colors
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
  static const Color textWhite = Colors.white;

  // Status Colors
  static const Color success = Colors.green;
  static const Color error = Colors.red;
  static const Color warning = Colors.orange;
  static const Color info = Colors.blue;

  // Card & Surface Colors
  static const Color cardBackground = Colors.white;
  static const Color divider = Color(0xFFE0E0E0);

  // AppBar Colors
  static const Color appBarBackground = primary;
  static const Color appBarForeground = textWhite;

  // Button Colors
  static const Color buttonPrimary = primary;
  static const Color buttonSecondary = Color(0xFF757575);

  // Deprecated Colors (for migration reference)
  @Deprecated('Use AppColors.primary instead')
  static const Color deepPurple = Colors.deepPurple;

  @Deprecated('Use AppColors.primary instead')
  static const Color purple = Colors.purple;
}
