import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

/// Centralized App Color Configuration
/// Edit values here to change colors across the entire app.
///
/// PRIMARY THEME: Bright Green
/// To change the theme, update the primary color values below.
class AppColors {
  AppColors._();

  // ─── PRIMARY BRAND COLORS ────────────────────────────────────────────────
  /// Main brand color - used for AppBar, buttons, highlights
  static const Color primary = Color(0xFF4CAF50);

  /// Darker shade of primary - used for gradients, pressed states
  static const Color primaryDark = Color(0xFF388E3C);

  /// Lighter shade of primary - used for backgrounds, chips
  static const Color primaryLight = Color(0xFFA5D6A7);

  /// Very light primary - used for card backgrounds, info boxes
  static const Color primarySurface = Color(0xFFE8F5E9);

  // ─── BACKGROUND COLORS ───────────────────────────────────────────────────
  static const Color background = Colors.white;
  static const Color backgroundGrey = Color(0xFFF5F5F5);
  static const Color cardBackground = Colors.white;

  // ─── TEXT COLORS ─────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textWhite = Colors.white;
  static const Color textHint = Color(0xFFBDBDBD);

  // ─── STATUS / SEMANTIC COLORS ────────────────────────────────────────────
  /// Success - keep green consistent with brand
  static const Color success = AppColors.primary;
  static const Color successSurface = Color(0xFFE8F5E9);

  /// Error / Danger
  static const Color error = Color(0xFFE53935);
  static const Color errorSurface = Color(0xFFFFEBEE);

  /// Warning
  static const Color warning = Color(0xFFFB8C00);
  static const Color warningSurface = Color(0xFFFFF3E0);

  /// Info - neutral blue, kept for informational UI only
  static const Color info = Color(0xFF1E88E5);
  static const Color infoSurface = Color(0xFFE3F2FD);

  // ─── UI COMPONENT COLORS ─────────────────────────────────────────────────
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFBDBDBD);
  static const Color iconDefault = Color(0xFF616161);
  static const Color shadow = Color(0x1A000000);

  // ─── APPBAR ───────────────────────────────────────────────────────────────
  static const Color appBarBackground = primary;
  static const Color appBarForeground = textWhite;

  // ─── BUTTONS ─────────────────────────────────────────────────────────────
  static const Color buttonPrimary = primary;
  static const Color buttonPrimaryText = textWhite;
  static const Color buttonSecondary = Color(0xFF757575);
  static const Color buttonSecondaryText = textWhite;

  // ─── ICON ACCENT COLORS (for quick-action cards, stat cards, etc.) ───────
  /// Use these instead of raw Colors.purple / Colors.blue for icon accents
  static const Color accentTeal = Color(0xFF26A69A);
  static const Color accentTealSurface = Color(0xFFE0F2F1);

  static const Color accentOrange = Color(0xFFFB8C00);
  static const Color accentOrangeSurface = Color(0xFFFFF3E0);

  static const Color accentBlue = Color(0xFF1E88E5);
  static const Color accentBlueSurface = Color(0xFFE3F2FD);

  static const Color accentGreen = primary;
  static const Color accentGreenSurface = primarySurface;

  // ─── GRADIENT ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
}
