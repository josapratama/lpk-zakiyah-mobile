import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

/// Centralized typography system.
/// Edit values here to change fonts and sizes across the entire app.
class AppTypography {
  AppTypography._();

  // ─── FONT FAMILY ─────────────────────────────────────────────────────────
  /// Change this to switch the entire app's font (e.g. 'Poppins', 'Nunito')
  static const String fontFamily = 'Roboto';

  // ─── FONT SIZES ───────────────────────────────────────────────────────────
  static const double displayLarge = 32;
  static const double displayMedium = 28;
  static const double displaySmall = 24;

  static const double headlineLarge = 22;
  static const double headlineMedium = 20;
  static const double headlineSmall = 18;

  static const double titleLarge = 16;
  static const double titleMedium = 15;
  static const double titleSmall = 14;

  static const double bodyLarge = 16;
  static const double bodyMedium = 14;
  static const double bodySmall = 13;

  static const double labelLarge = 13;
  static const double labelMedium = 12;
  static const double labelSmall = 11;

  static const double caption = 10;

  // ─── FONT WEIGHTS ─────────────────────────────────────────────────────────
  static const FontWeight bold = FontWeight.bold;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight regular = FontWeight.normal;

  // ─── LINE HEIGHTS ─────────────────────────────────────────────────────────
  static const double lineHeightTight = 1.2;
  static const double lineHeightNormal = 1.4;
  static const double lineHeightRelaxed = 1.6;

  // ─── PREDEFINED TEXT STYLES ──────────────────────────────────────────────
  static const TextStyle appBarTitle = TextStyle(
    fontSize: titleLarge,
    fontWeight: bold,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: titleLarge,
    fontWeight: bold,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: titleSmall,
    fontWeight: semiBold,
  );

  static const TextStyle cardSubtitle = TextStyle(
    fontSize: labelMedium,
    fontWeight: regular,
  );

  static const TextStyle bodyText = TextStyle(
    fontSize: bodyMedium,
    height: lineHeightNormal,
  );

  static const TextStyle caption_ = TextStyle(
    fontSize: labelSmall,
    fontWeight: regular,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: bodyMedium,
    fontWeight: semiBold,
  );

  static const TextStyle badge = TextStyle(
    fontSize: caption,
    fontWeight: bold,
  );

  // ─── THEME TEXT THEME ────────────────────────────────────────────────────
  static TextTheme get textTheme => const TextTheme(
        displayLarge: TextStyle(fontSize: displayLarge, fontWeight: bold),
        displayMedium: TextStyle(fontSize: displayMedium, fontWeight: bold),
        displaySmall: TextStyle(fontSize: displaySmall, fontWeight: bold),
        headlineLarge: TextStyle(fontSize: headlineLarge, fontWeight: semiBold),
        headlineMedium:
            TextStyle(fontSize: headlineMedium, fontWeight: semiBold),
        headlineSmall: TextStyle(fontSize: headlineSmall, fontWeight: semiBold),
        titleLarge: TextStyle(fontSize: titleLarge, fontWeight: semiBold),
        titleMedium: TextStyle(fontSize: titleMedium, fontWeight: medium),
        titleSmall: TextStyle(fontSize: titleSmall, fontWeight: medium),
        bodyLarge: TextStyle(fontSize: bodyLarge, height: lineHeightNormal),
        bodyMedium: TextStyle(fontSize: bodyMedium, height: lineHeightNormal),
        bodySmall: TextStyle(fontSize: bodySmall, height: lineHeightNormal),
        labelLarge: TextStyle(fontSize: labelLarge, fontWeight: medium),
        labelMedium: TextStyle(fontSize: labelMedium),
        labelSmall: TextStyle(fontSize: labelSmall),
      );
}
