import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';
import 'app_spacing.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

/// Single entry point for the app's ThemeData.
/// Import this in main.dart: theme: AppTheme.light
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: AppTypography.fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.primaryDark,
          surface: AppColors.background,
          error: AppColors.error,
        ),
        textTheme: AppTypography.textTheme,

        // AppBar
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.appBarBackground,
          foregroundColor: AppColors.appBarForeground,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: AppTypography.titleLarge,
            fontWeight: AppTypography.bold,
            color: AppColors.appBarForeground,
          ),
          iconTheme: IconThemeData(color: AppColors.appBarForeground),
        ),

        // ElevatedButton
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonPrimary,
            foregroundColor: AppColors.buttonPrimaryText,
            minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
            textStyle: AppTypography.buttonText,
            shape: RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedMd,
            ),
            elevation: 0,
          ),
        ),

        // OutlinedButton
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
            textStyle: AppTypography.buttonText,
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedMd,
            ),
          ),
        ),

        // TextButton
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            textStyle: AppTypography.buttonText,
          ),
        ),

        // InputDecoration
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.background,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          border: OutlineInputBorder(
            borderRadius: AppSpacing.roundedMd,
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppSpacing.roundedMd,
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppSpacing.roundedMd,
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: AppSpacing.roundedMd,
            borderSide: const BorderSide(color: AppColors.error),
          ),
          hintStyle: const TextStyle(
            color: AppColors.textHint,
            fontSize: AppTypography.bodyMedium,
          ),
        ),

        // Card
        cardTheme: CardThemeData(
          color: AppColors.cardBackground,
          elevation: AppSpacing.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.roundedLg,
          ),
          margin: EdgeInsets.zero,
        ),

        // Chip
        chipTheme: ChipThemeData(
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.backgroundGrey,
          labelStyle: const TextStyle(
            fontSize: AppTypography.labelMedium,
            fontWeight: AppTypography.medium,
          ),
          padding: AppSpacing.chipPadding,
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.roundedFull,
          ),
        ),

        // FAB
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          elevation: 4,
        ),

        // Switch
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? AppColors.primary : null,
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? AppColors.primaryLight
                : null,
          ),
        ),

        // ProgressIndicator
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.primary,
        ),

        // Divider
        dividerTheme: const DividerThemeData(
          color: AppColors.divider,
          thickness: 1,
          space: 1,
        ),

        // BottomNavigationBar
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.background,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          elevation: 8,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: TextStyle(
            fontSize: AppTypography.labelSmall,
            fontWeight: AppTypography.semiBold,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: AppTypography.labelSmall,
          ),
        ),

        // TabBar
        tabBarTheme: const TabBarThemeData(
          labelColor: AppColors.textWhite,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          labelStyle: TextStyle(
            fontSize: AppTypography.labelLarge,
            fontWeight: AppTypography.semiBold,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: AppTypography.labelLarge,
          ),
        ),

        // Scaffold
        scaffoldBackgroundColor: const Color(0xFFF8FAF8),
      );
}
