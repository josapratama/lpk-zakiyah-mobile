import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

/// Centralized spacing & sizing system.
/// Based on an 4pt grid — all values are multiples of 4.
class AppSpacing {
  AppSpacing._();

  // ─── BASE UNIT ────────────────────────────────────────────────────────────
  static const double _base = 4.0;

  // ─── SPACING SCALE ────────────────────────────────────────────────────────
  static const double xs = _base * 1; // 4
  static const double sm = _base * 2; // 8
  static const double md = _base * 3; // 12
  static const double lg = _base * 4; // 16
  static const double xl = _base * 5; // 20
  static const double xxl = _base * 6; // 24
  static const double xxxl = _base * 8; // 32

  // ─── BORDER RADIUS ────────────────────────────────────────────────────────
  static const double radiusXs = 6;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusXxl = 24;
  static const double radiusFull = 999; // pill shape

  static BorderRadius get roundedXs => BorderRadius.circular(radiusXs);
  static BorderRadius get roundedSm => BorderRadius.circular(radiusSm);
  static BorderRadius get roundedMd => BorderRadius.circular(radiusMd);
  static BorderRadius get roundedLg => BorderRadius.circular(radiusLg);
  static BorderRadius get roundedXl => BorderRadius.circular(radiusXl);
  static BorderRadius get roundedXxl => BorderRadius.circular(radiusXxl);
  static BorderRadius get roundedFull => BorderRadius.circular(radiusFull);

  // ─── ICON SIZES ───────────────────────────────────────────────────────────
  static const double iconXs = 14;
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double iconXl = 36;
  static const double iconXxl = 48;

  // ─── COMPONENT SIZES ─────────────────────────────────────────────────────
  static const double buttonHeight = 50;
  static const double inputHeight = 52;
  static const double appBarHeight = 56;
  static const double cardElevation = 0;
  static const double avatarSm = 36;
  static const double avatarMd = 48;
  static const double avatarLg = 64;
  static const double avatarXl = 80;

  // ─── PADDING PRESETS ─────────────────────────────────────────────────────
  static const EdgeInsets pagePadding = EdgeInsets.all(xl);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets listItemPadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: md);
  static const EdgeInsets chipPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: xs);

  // ─── SHADOW ───────────────────────────────────────────────────────────────
  static List<BoxShadow> get shadowSm => [
        BoxShadow(
          color: const Color(0x0A000000),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get shadowMd => [
        BoxShadow(
          color: const Color(0x0D000000),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get shadowLg => [
        BoxShadow(
          color: const Color(0x14000000),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  /// Colored shadow — useful for cards with accent colors
  static List<BoxShadow> coloredShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.15),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}
